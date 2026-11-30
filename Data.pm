use v5.40;
use lib '.';
package Data;
use Wow qw/+Wowclass/;
use Wow::Types qw/Character CharName/;
use Syntax::Keyword::Junction qw(any none);
use Syntax::Keyword::Assert;
use syntax gather => {
  gather => { -as => 'rgather' },
  take   => { -as => 'rtake' },
};
use YAML::PP;
use Types::Path::Tiny qw(Path);
use Zydeco toolkit => 'Moose';

BEGIN {
  # https://github.com/tobyink/p5-zydeco/issues/15
  package Data::Types;
  use Type::Library -base, -extends => [ 'Wow::Types' ];
}

my $yaml = YAML::PP->new;
$yaml->schema->add_representer(
  class_matches => 1,
  code => sub ($rep, $node) {
    my $to_data = $node->{value}->can('to_data') or return 0;
    $node->{data} = $node->{value}->$to_data;
    return 1;
  }
);

class Updater with ::MooseX::Clone {
  has filename (
    is => ro,
    type => Path
  );
  has characters (
    is => ro,
    type => ArrayRef[Character]
  );

  factory updater_from_file(Path $file) {
    my @char = map { Wow->char_from_data(%$_) } $yaml->load_string($file->slurp_utf8);
    $class->new(filename => $file, characters => \@char);
  }

  method save() {
    $self->filename->spew_utf8($yaml->dump_string($self->characters->@*));
  }

  method update_char(Character $char) {
    my @char = map { $_->name eq $char->name ? $char : $_ } $self->characters->@*;
    $self->clone(characters => \@char);
  }

  method rename_char($old_name, $new_name) {
    my @char = $self->characters->@*;
    my @name = map {$_->name} @char;
    assert($old_name ne $new_name, "Cannot rename $old_name to itself");
    assert(any(@name) eq $old_name, "$old_name does not exist");
    assert(none(@name) eq $new_name, "$new_name already exists");
    my @updated = map { $_->name eq $old_name ? $_->with_name($new_name) : $_ } $self->characters->@*;
    $self->clone(characters => \@updated);
  }

  method add_char(Character $char) {
    my @char = $self->characters->@*;
    my @name = map {$_->name} @char;
    assert(none(@name) eq $char->name, $char->name . " already exists");
    $self->clone(characters => [@char, $char]);
  }
}

interface Operation {
  requires perform(Updater);
  requires message();
}

class Operation::CharacterUpdate with Operation {
  param character ( type => Character );
  param change ( type => NonEmptySimpleStr );

  factory new_character_update(Character $char, $change) {
    $class->new(character => $char, change => $change);
  }

  method perform(Updater $updater) {
    $updater->update_char($self->character)->save;
  }

  method message() {
    my $s = "Updated character " . $self->character->name . " (" . $self->change . ")\n";
    $s .= $self->character->introduction;
    $s
  }
}

class Operation::CharacterRename with Operation {
  param old_name, new_name ( type => CharName );

  factory new_character_rename($old_name, $new_name) {
    $class->new(old_name => $old_name, new_name => $new_name);
  }

  method perform(Updater $updater) {
    $updater->rename_char($self->old_name, $self->new_name)->save;
  }

  method message() {
    "Renaming " . $self->old_name . " to " . $self->new_name;
  }
}

class Operation::CharacterAdd with Operation {
  param character ( type => Character );

  factory new_character_add(Character $char) {
    $class->new(character => $char);
  }

  method perform(Updater $updater) {
    $updater->add_char($self->character)->save;
  }

  method message() {
    "Adding " . $self->character->name;
  }
}

# `Operation` but idempotent
interface Result {
  requires message();
}

class Result::CharList with Result {
  param chars ( type => ArrayRef[Character] );

  factory new_char_list(ArrayRef[Character] $chars) {
    $class->new(chars => $chars);
  }

  method message() {
    join "\n", rgather {
      rtake "Characters:";
      for my $char ($self->chars->@*) {
        rtake $char->introduction;
      }
    }
  }
}

class Result::CheckClasses with Result {
  param missing ( type => ArrayRef[Wowclass] );

  factory new_check_classes(ArrayRef[Wowclass] $missing) {
    $class->new(missing => $missing);
  }

  method message() {
    if ($self->missing->@*) {
      "Missing classes: " . join ", ", $self->missing->@*;
    } else {
      "All classes OK"
    }
  }
}

class Result::Unchanged with Result {
  param character ( type => Character );
  param reason ( type => NonEmptySimpleStr );

  factory new_unchanged(Character $char, $reason) {
    $class->new(character => $char, reason => $reason);
  }

  method message() {
    $self->character->name . " " . $self->reason;
  }
}

interface Error {
  requires message();
}

class Error::CharacterAlreadyExists with Error {
  param name ( type => CharName );

  factory new_character_already_exists_error(CharName $name) {
    $class->new(name => $name);
  }

  method message() {
    $self->name . " already exists";
  }
}

class Error::CharacterNotFound with Error {
  param name ( type => CharName );

  factory new_character_not_found_error(CharName $name) {
    $class->new(name => $name);
  }

  method message() {
    $self->name . " not found";
  }
}

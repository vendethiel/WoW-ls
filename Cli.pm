use v5.40;
use lib '.';
package Cli;
use Data;
use Wow qw/+Wowclass/;
use Wow::Types qw/Character Perk CharName/;
use Zydeco;
use Syntax::Keyword::Junction qw(any);
use List::Util qw(first);
use results;
use Errors;
use MooseX::App;
app_exclude 'Cli::Types', 'Cli::Named', 'Cli::Perked';

role Named(Int $pos) {
  param name (
    type => CharName,
    traits => ['AppOption'],
    cmd_type => 'parameter',
    cmd_position => $pos,
  );

  around run(Slurpy[HashRef] *rest, ArrayRef[Character] $chars) {
    my $found = first { $_->name eq $self->name } $chars->@*;
    return CharacterNotFound->err(name => $self->name) unless $found;
    $self->$next($arg->rest->%*, found => $found, $chars);
  }
}

role Perked(Int $pos) {
  param perk (
    type => Perk,
    traits => ['AppOption'],
    cmd_type => 'parameter',
    cmd_position => $pos,
  );
}

class Ls {
  toolkit Moose (App::Command);

  method run(ArrayRef[Character] $chars) = ok(Data->new_char_list($chars));
}

class Check {
  toolkit Moose (App::Command);

  method run(ArrayRef[Character] $chars) {
    my %have = map { $_->wowclass => 1 } $chars->@*;
    ok(Data->new_check_classes([grep { !$have{$_} } Wowclass->values->@*]));
  }
}

class Perk::Add {
  toolkit Moose (App::Command);
  with Named(1), Perked(2);

  method run(Character *found, ArrayRef[Character] $chars) {
    return ok(Data->new_unchanged($arg->found, 'already has ' . $self->perk->name)) if $arg->found->has_perk($self->perk);
    ok(Data->new_character_update($arg->found->with_perk($self->perk), 'added perk'));
  }
}

class Perk::Rm {
  toolkit Moose (App::Command);
  with Named(1), Perked(2);

  method run(Character *found, ArrayRef[Character] $chars) {
    return ok(Data->new_unchanged($arg->found, "doesn't have " . $self->perk->name)) unless $arg->found->has_perk($self->perk);
    ok(Data->new_character_update($arg->found->without_perk($self->perk), 'removed perk'));
  }
}

class Reclass {
  toolkit Moose (App::Command);
  with Named(1);
  param wowclass (
    type => Wowclass,
    traits => ['AppOption'],
    cmd_type => 'parameter',
    cmd_position => 2,
  );

  method run(Character *found, ArrayRef[Character] $chars) {
    my $updated = $arg->found->with_class($self->wowclass);
    ok(Data->new_character_update($updated, 'class'));
  }
}

class Level {
  toolkit Moose (App::Command);
  with Named(1);
  param level (
    type => Wow::Types::Level,
    traits => ['AppOption'],
    cmd_type => 'parameter',
    cmd_position => 2,
  );

  method run(Character *found, ArrayRef[Character] $chars) {
    my $updated = $arg->found->with_level($self->level);
    ok(Data->new_character_update($updated, 'level'));
  }
}

class Rename {
  toolkit Moose (App::Command);
  with Named(1);
  param new_name (
    type => CharName,
    traits => ['AppOption'],
    cmd_type => 'parameter',
    cmd_position => 2
  );

  method run(Character *found, ArrayRef[Character] $chars) {
    if ($self->new_name eq any(map {$_->name} $chars->@*)) {
      CharacterAlreadyExists->err(name => $self->new_name);
    } else {
      ok(Data->new_character_rename($arg->found->name, $self->new_name));
    }
  }
}

class Add {
  toolkit Moose (App::Command);
  param name (
    type => CharName,
    traits => ['AppOption'],
    cmd_type => 'parameter',
    cmd_position => 1
  );
  param wowclass (
    type => Wowclass,
    traits => ['AppOption'],
    cmd_type => 'parameter',
    cmd_position => 2
  );
  param level (
    type => Wow::Types::Level,
    traits => ['AppOption'],
    cmd_type => 'parameter',
    cmd_position => 3
  );

  method run(ArrayRef[Character] $chars) {
    if ($self->name eq any(map {$_->name} $chars->@*)) {
      CharacterAlreadyExists->err(name => $self->name);
    } else {
      my $char = Wow->char_from_data(name => $self->name, wowclass => $self->wowclass, level => $self->level);
      ok(Data->new_character_add($char));
    }
  }
}

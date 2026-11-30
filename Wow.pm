use v5.40;
use lib '.';
package Wow;
use Zydeco toolkit => 'Moose', declare => [qw(Perk Character)];
use assign::0;
use Syntax::Keyword::Junction qw(any);
use syntax gather => {
  gather => { -as => 'rgather' },
  take   => { -as => 'rtake' },
};
use Exporter::Almighty -setup => {
  enum => {
    Wowclass => [qw/rogue mage priest druid warrior warlock hunter deathknight paladin shaman/],
    Mountperk => [qw/mountwotlk mountbc mount60 mount40/],
  },
};
use List::Util qw(first);

BEGIN {
  # https://github.com/tobyink/p5-zydeco/issues/15
  package Wow::Types;
  use Type::Library -base, -utils;
  use Types::Common qw(IntRange NonEmptySimpleStr);
  declare Level => as IntRange[1, 90];
  declare CharName => as NonEmptySimpleStr;
}

class Perk {
  param name (
    is => ro,
    enum => Mountperk,
  );

  coerce from Mountperk via from_string {
    return $class->new(name => $_);
  }

  multi factory new_perk(Str $perk) {
    $class->from_string($perk);
  }
  multi factory new_perk(HashRef $opts) {
    $class->new(%$opts)
  }
}

class Character with ::MooseX::Clone {
  param name (type => Wow::Types::CharName, is => ro);
  param level (type => Wow::Types::Level, is => ro);
  param wowclass (
    is => ro,
    type => Wowclass,
    handles => 1,
  );
  param perks (
    is => ro,
    type => ArrayRef[Perk],
    default => sub { [] },
    handles_via => 'Array',
    handles => { has_perks => 'count' },
  );

  factory char_from_data(%data) {
    my @perks = map { Wow->new_perk($_) } ($data{'perks'} // [])->@*;
    return $class->new(%data{qw/name wowclass level/}, perks => \@perks)
  }

  method perk_names = map { $_->name } $self->perks->@*;
  method to_data = +{ $self->%{qw/name wowclass level/}, perks => [$self->perk_names] };

  method introduction() {
    my {$name, $wowclass, $level} = $self;
    join "\n", rgather {
      rtake "$name ($wowclass) lvl $level";

      if (my $mount_perk = $self->mount_perk) {
        rtake " - $mount_perk";
      }
    }
  }

  method with_perk(Perk $new_perk) {
    return $self if $self->has_perk($new_perk);
    my @perks = ($self->perks->@*, $new_perk);
    $self->clone(perks => \@perks);
  }

  method without_perk(Perk $perk) {
    return $self if !$self->has_perk($perk);
    my @perks = grep {$_->name ne $perk->name} $self->perks->@*;
    $self->clone(perks => \@perks);
  }

  method mount_perk() {
    first { $self->has_perk($_) } Mountperk->values->@*;
  }

  method with_class(Wowclass $wowclass) = $self->clone(wowclass => $wowclass);
  method with_level(Wow::Types::Level $level) = $self->clone(level => $level);
  method with_name(Wow::Types::CharName $name) = $self->clone(name => $name);

  method has_perk(Perk $perk) = any(map {$_->name} $self->perks->@*) eq $perk->name;
}

use v5.40;
use lib '.';
package Cli;
use Data;
use Wow qw/+Wowclass/;
use Wow::Types qw/Character Perk CharName/;
use Zydeco;
use Syntax::Keyword::Junction qw(any);
use List::Util qw(first);
use MooseX::App;
app_exclude 'Cli::Types', 'Cli::Named', 'Cli::Perked';

role Named(Int $pos) {
  param name (
    type => CharName,
    traits => ['AppOption'],
    cmd_type => 'parameter',
    cmd_position => $pos,
  );
  has found (
    is => rw,
    type => Character
  );

  around run($chars) {
    my $found = first { $_->name eq $self->name } $chars->@*;
    if ($found) {
      $self->found($found);
      $self->$next($chars);
    } else {
      Data->new_character_not_found_error($self->name());
    }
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

  method run($chars) = Data->new_char_list($chars);
}

class Check {
  toolkit Moose (App::Command);

  method run($chars) {
    my %have = map { $_->wowclass => 1 } $chars->@*;
    Data->new_check_classes([grep { !$have{$_} } Wowclass->values->@*]);
  }
}

class Perk::Add {
  toolkit Moose (App::Command);
  with Named(1), Perked(2);

  method run($) {
    return Data->new_unchanged($self->found, 'already has ' . $self->perk->name) if $self->found->has_perk($self->perk);
    Data->new_character_update($self->found->with_perk($self->perk), 'added perk');
  }
}

class Perk::Rm {
  toolkit Moose (App::Command);
  with Named(1), Perked(2);

  method run($) {
    return Data->new_unchanged($self->found, "doesn't have " . $self->perk->name) unless $self->found->has_perk($self->perk);
    Data->new_character_update($self->found->without_perk($self->perk), 'removed perk');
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

  method run($) {
    my $updated = $self->found->with_class($self->wowclass);
    Data->new_character_update($updated, 'class');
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

  method run($) {
    my $updated = $self->found->with_level($self->level);
    Data->new_character_update($updated, 'level');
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

  method run($chars) {
    if ($self->new_name eq any(map {$_->name} $chars->@*)) {
      Data->new_character_already_exists_error($self->new_name);
    } else {
      Data->new_character_rename($self->found->name, $self->new_name);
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

  method run($chars) {
    if ($self->name eq any(map {$_->name} $chars->@*)) {
      Data->new_character_already_exists_error($self->name);
    } else {
      my $char = Wow->char_from_data(name => $self->name, wowclass => $self->wowclass, level => $self->level);
      Data->new_character_add($char);
    }
  }
}

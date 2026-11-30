use v5.40;
use lib '.';
use Test::More;
use Test::Exception;
use Wow qw/+Wowclass/;
use Data;
use Cli;

my @chars = map { Wow->char_from_data(%$_) } (
  { name => 'Main', wowclass => 'mage', level => 80, perks => ['mountwotlk'] },
  { name => 'Alt', wowclass => 'rogue', level => 70 },
);

subtest 'ls' => sub {
  is_deeply [map { $_->name } Cli::Ls->new->run(\@chars)->unwrap->chars->@*], [qw(Main Alt)], 'Lists every character';
};

subtest 'check' => sub {
  is_deeply Cli::Check->new->run(\@chars)->unwrap->missing,
    [grep { $_ ne 'mage' && $_ ne 'rogue' } Wowclass->values->@*],
    'Missing classes in declaration order';
  is_deeply Cli::Check->new->run([])->unwrap->missing, Wowclass->values, 'Every class missing without characters';
};

subtest 'perk add' => sub {
  ok Data::is_Operation(Cli::Perk::Add->new(name => 'Alt', perk => 'mount60')->run(\@chars)->unwrap), 'New perk is an update';
  my $same = Cli::Perk::Add->new(name => 'Main', perk => 'mountwotlk')->run(\@chars)->unwrap;
  ok Data::is_Result($same), 'Owned perk changes nothing';
  is $same->message, 'Main already has mountwotlk', 'And says so';
};

subtest 'perk rm' => sub {
  ok Data::is_Operation(Cli::Perk::Rm->new(name => 'Main', perk => 'mountwotlk')->run(\@chars)->unwrap), 'Owned perk is an update';
  ok Data::is_Result(Cli::Perk::Rm->new(name => 'Alt', perk => 'mount40')->run(\@chars)->unwrap), 'Missing perk changes nothing';
};

subtest 'unknown perk' => sub {
  throws_ok { Cli::Perk::Add->new(name => 'Main', perk => 'mount30') } qr/did not pass type constraint "Perk"/, 'Rejected by the Perk type, not the coercion';
};

subtest 'reclass' => sub {
  my $update = Cli::Reclass->new(name => 'Alt', wowclass => 'priest')->run(\@chars)->unwrap;
  ok Data::is_Operation($update), 'Reclass is an update';
  is $update->character->wowclass, 'priest', 'With the new class';
  is Cli::Reclass->new(name => 'Nobody', wowclass => 'priest')->run(\@chars)->unwrap_err, 'Nobody not found', 'Unknown character is an error';
};

subtest 'level' => sub {
  my $update = Cli::Level->new(name => 'Alt', level => 75)->run(\@chars)->unwrap;
  ok Data::is_Operation($update), 'Level is an update';
  is $update->character->level, 75, 'With the new level';
  is Cli::Level->new(name => 'Nobody', level => 75)->run(\@chars)->unwrap_err, 'Nobody not found', 'Unknown character is an error';
};

subtest 'add' => sub {
  is Cli::Add->new(name => 'Alt', wowclass => 'mage', level => 10)->run(\@chars)->unwrap_err, 'Alt already exists', 'Existing name is an error';
  ok Data::is_Operation(Cli::Add->new(name => 'New', wowclass => 'mage', level => 10)->run(\@chars)->unwrap), 'New name is added';
};

subtest 'rename' => sub {
  is Cli::Rename->new(name => 'Alt', new_name => 'Main')->run(\@chars)->unwrap_err, 'Main already exists', 'Existing name is an error';
  is Cli::Rename->new(name => 'Nobody', new_name => 'Other')->run(\@chars)->unwrap_err, 'Nobody not found', 'Unknown character is an error';
  ok Data::is_Operation(Cli::Rename->new(name => 'Alt', new_name => 'Other')->run(\@chars)->unwrap), 'Rename is an operation';
};

done_testing;

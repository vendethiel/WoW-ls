use v5.40;
use lib '.';
use Test::More;
use Wow qw/+Wowclass/;
use Data;
use Cli;

my @chars = map { Wow->char_from_data(%$_) } (
  { name => 'Main', wowclass => 'mage', level => 80, perks => ['mountwotlk'] },
  { name => 'Alt', wowclass => 'rogue', level => 70 },
);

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

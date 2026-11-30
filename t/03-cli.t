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
  is_deeply Cli::Check->new->run(\@chars)->missing,
    [grep { $_ ne 'mage' && $_ ne 'rogue' } Wowclass->values->@*],
    'Missing classes in declaration order';
  is_deeply Cli::Check->new->run([])->missing, Wowclass->values, 'Every class missing without characters';
};

subtest 'perk add' => sub {
  ok Data::is_Operation(Cli::Perk::Add->new(name => 'Alt', perk => 'mount60')->run(\@chars)), 'New perk is an update';
  my $same = Cli::Perk::Add->new(name => 'Main', perk => 'mountwotlk')->run(\@chars);
  ok Data::is_Result($same), 'Owned perk changes nothing';
  is $same->message, 'Main already has mountwotlk', 'And says so';
};

subtest 'perk rm' => sub {
  ok Data::is_Operation(Cli::Perk::Rm->new(name => 'Main', perk => 'mountwotlk')->run(\@chars)), 'Owned perk is an update';
  ok Data::is_Result(Cli::Perk::Rm->new(name => 'Alt', perk => 'mount40')->run(\@chars)), 'Missing perk changes nothing';
};

subtest 'add' => sub {
  ok Data::is_Error(Cli::Add->new(name => 'Alt', wowclass => 'mage', level => 10)->run(\@chars)), 'Existing name is an error';
  ok Data::is_Operation(Cli::Add->new(name => 'New', wowclass => 'mage', level => 10)->run(\@chars)), 'New name is added';
};

subtest 'rename' => sub {
  ok Data::is_Error(Cli::Rename->new(name => 'Alt', new_name => 'Main')->run(\@chars)), 'Existing name is an error';
  ok Data::is_Error(Cli::Rename->new(name => 'Nobody', new_name => 'Other')->run(\@chars)), 'Unknown character is an error';
  ok Data::is_Operation(Cli::Rename->new(name => 'Alt', new_name => 'Other')->run(\@chars)), 'Rename is an operation';
};

done_testing;

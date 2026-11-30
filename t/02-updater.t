use v5.40;
use utf8;
use lib '.';
use Test::More;
use Test::Exception;
use Path::Tiny;
use Data;

my $dir = Path::Tiny->tempdir;

subtest 'empty file' => sub {
  my $file = $dir->child('empty.yml');
  $file->touch;
  is scalar Data->updater_from_file("$file")->characters->@*, 0, 'No characters';
};

subtest 'round-trip' => sub {
  my $file = $dir->child('chars.yml');
  $file->touch;
  my $char = Wow->char_from_data(name => 'Véndé', wowclass => 'mage', level => 80, perks => ['mountwotlk']);
  Data->updater_from_file("$file")->add_char($char)->save;

  unlike $file->slurp_utf8, qr/!!perl/, 'No Perl object tags in the file';
  like $file->slurp_utf8, qr/^- mountwotlk$/m, 'Perks stored as names';

  my ($loaded) = Data->updater_from_file("$file")->characters->@*;
  is $loaded->name, 'Véndé', 'Accented name survives';
  is $loaded->level, 80, 'Level survives';
  is $loaded->mount_perk, 'mountwotlk', 'Perk survives';
};

subtest 'perks saved as hashes' => sub {
  my $file = $dir->child('old.yml');
  $file->spew_utf8("---\nname: Alt\nwowclass: rogue\nlevel: 70\nperks:\n- name: mount60\n");
  my ($alt) = Data->updater_from_file("$file")->characters->@*;
  is $alt->mount_perk, 'mount60', 'Perk read from its hash form';
};

subtest 'assertions' => sub {
  my $file = $dir->child('assert.yml');
  $file->touch;
  my $updater = Data->updater_from_file("$file")
    ->add_char(Wow->char_from_data(name => 'Main', wowclass => 'mage', level => 80))
    ->add_char(Wow->char_from_data(name => 'Alt', wowclass => 'rogue', level => 70));

  throws_ok { $updater->rename_char('Alt', 'Alt') } qr/Cannot rename Alt to itself/, 'Rename onto itself';
  throws_ok { $updater->rename_char('Nobody', 'Other') } qr/Nobody does not exist/, 'Rename unknown character';
  throws_ok { $updater->rename_char('Alt', 'Main') } qr/Main already exists/, 'Rename onto existing name';
  throws_ok { $updater->add_char(Wow->char_from_data(name => 'Alt', wowclass => 'mage', level => 1)) } qr/Alt already exists/, 'Add existing name';
  lives_ok { $updater->rename_char('Alt', 'Other') } 'Valid rename';
};

done_testing;

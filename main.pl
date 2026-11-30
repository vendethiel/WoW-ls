#!/usr/bin/env perl
use v5.40;
use lib '.';
use Cli;
use Data;

my $updater = Data->updater_from_file('chars.yml');
Cli->new_with_command->run($updater->characters)->match(
  ok => sub ($done) {
    $done->perform($updater) if Data::is_Operation($done);
    say $done->message;
  },
  err => sub ($e) {
    say STDERR "Error: $e";
    exit 1;
  },
);

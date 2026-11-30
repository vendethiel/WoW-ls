use v5.40;
package Errors;
use results::exceptions (
  CharacterNotFound      => { has => ['name'], to_string => sub ($e) { $e->name . ' not found' } },
  CharacterAlreadyExists => { has => ['name'], to_string => sub ($e) { $e->name . ' already exists' } },
);
use Exporter::Almighty -setup => {
  tag => { default => [qw(CharacterNotFound CharacterAlreadyExists)] },
};

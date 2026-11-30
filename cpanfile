requires 'perl', '5.040';

# OO + types
requires 'Zydeco';
requires 'MooseX::Enumeration';
requires 'MooseX::Clone';
requires 'MooseX::App';
requires 'Types::Common';
requires 'Exporter::Almighty';

# syntax toys
requires 'assign::0';
requires 'syntax';
requires 'Syntax::Feature::Gather';
requires 'Syntax::Keyword::Junction';
requires 'Syntax::Keyword::Assert';
requires 'Switch::Right';

# storage
requires 'YAML::PP';
requires 'Path::Tiny';
requires 'Types::Path::Tiny';
requires 'Sub::HandlesVia';

# B::Hooks::EndOfScope requires this to work properly
requires 'Variable::Magic';

on test => sub {
    requires 'Test::More';
    requires 'Test::Exception';
};

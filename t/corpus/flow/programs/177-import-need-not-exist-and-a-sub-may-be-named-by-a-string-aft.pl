# `import` need not exist, and a sub may be named by a string after `\&`
use v5.44;
sub f { 7 }
Foo->import;
my $name = 'f';
my $code = \&$name;
#: $code  CodeRef

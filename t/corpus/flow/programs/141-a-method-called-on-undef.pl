# a method called on undef
use v5.44;
my $o;
$o->name;    # certain: Can't call method "name" on an undefined value

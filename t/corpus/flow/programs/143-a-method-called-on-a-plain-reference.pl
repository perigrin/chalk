# a method called on a plain reference
use v5.44;
my $o = {};
$o->name;    # certain: Can't call method "name" on unblessed reference

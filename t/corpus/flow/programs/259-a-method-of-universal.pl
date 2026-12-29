# a method of UNIVERSAL
use v5.44;
sub UNIVERSAL::hello { return [] }
my $o = bless {}, 'Dog';
my $got = $o->hello;
#: $got  ArrayRef

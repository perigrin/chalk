# a value before the arguments may write one
use v5.44;
my $x = 1;
our $w = sub { $x = []; return 1 };
sub opt { my %h = (d => $w->(), @_); return $h{a} }
my $got = opt(a => $x);
#~ $got  Undef | Str | Int | ArrayRef

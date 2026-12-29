# an empty string is an empty pattern
use v5.44;
my $ok = 'x' =~ /(x)|y/;
my ($got) = 'x' =~ '';
#~ $got  Str | Undef

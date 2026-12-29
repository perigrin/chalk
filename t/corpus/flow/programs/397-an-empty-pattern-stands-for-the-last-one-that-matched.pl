# an empty pattern stands for the last one that matched
use v5.44;
my $is_there = 'y' =~ /(x)|y/;
my ($got) = 'y' =~ //;
#~ $got  Str | Undef

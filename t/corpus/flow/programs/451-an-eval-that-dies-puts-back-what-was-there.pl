# an eval that dies puts back what was there
use v5.44;
eval { 'a' =~ /(a)/ or die; die "no\n" };
#~ $1  Str | Undef

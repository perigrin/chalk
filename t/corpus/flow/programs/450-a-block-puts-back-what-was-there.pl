# a block puts back what was there
use v5.44;
'k' =~ /(k)/ or die;
{ 'ab' =~ /(x)?(b)/ or die; }
#~ $1  Str | Undef
#~ $2  Str | Undef
#: $3  Undef

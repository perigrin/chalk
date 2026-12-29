# a group that is to match no times is passed over
use v5.44;
'b' =~ /(a){0}b/ or die;
#~ $1  Str | Undef

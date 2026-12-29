# a verb may end the match before a group
use v5.44;
'ab' =~ /a(*ACCEPT)(b)/ or die;
#~ $1  Str | Undef

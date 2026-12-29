# the next turn of a loop sees what this one matched, and the code after it does not
use v5.44;
'ab' =~ /(a)(b)/ or die;
for my $turn (1, 2) {
    #: $2  Str | Undef
    'x' =~ /x/ or die;
}
#~ $2  Str | Undef

# a sub has what its caller matched
use v5.44;
sub seen {
    #~ $1  Str | Undef
    'b' =~ /(b)(b)?/ or die;
    #: $1  Str
}
'a' =~ /(a)/ or die;
seen();
#: $1  Str
#: $2  Undef

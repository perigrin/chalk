# a match that failed leaves what was there
# runs: | a
use v5.44;
my $text = $ARGV[0] // 'z';
'k' =~ /(k)/ or die;
if ( $text !~ /(a)(b)?/ ) {
    #: $1  Str
    #: $2  Undef
}
else {
    #: $1  Str
    #~ $2  Str | Undef
}

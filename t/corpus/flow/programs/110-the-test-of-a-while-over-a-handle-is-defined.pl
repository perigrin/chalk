# the test of a while over a handle is defined
use v5.44;
while (my $l = <DATA>) {
    #: $l  Str
}
__DATA__
0

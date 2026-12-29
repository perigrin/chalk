# a queue in a loop
use v5.44;
my @todo = ( 1, 'abc' );
while (@todo) {
    my $next = shift @todo;
    #~ $next  Str | Undef
}

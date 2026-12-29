# a list view of an object is another array each time
use v5.44;
package Queue {
    use overload '@{}' => sub { return [ $_[0]{items}->@* ] }, fallback => 1;
    sub new  { return bless { items => [7] }, shift }
    sub take { return shift $_[0]{items}->@* }
}
my $q = Queue->new;
if (defined $q->[0]) {
    $q->take;
    #~ $q->[0]  Int | Undef
}

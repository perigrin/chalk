# an element with a key in a variable
use v5.44;
my %h = (a => 'x', b => undef);
my $k = 'a';
if (defined $h{$k}) {
    #: $h{$k}  Str
    $k = 'b';
    #~ $h{$k}  Str | Undef
}

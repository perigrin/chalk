# a key that a match writes
use v5.44;
my %h = (a => 'x', b => undef);
'a' =~ /(.)/;
if (defined $h{$1}) {
    'b' =~ /(.)/;
    #~ $h{$1}  Str | Undef
}

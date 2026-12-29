# an undef that is matched before it is tested is still an undef
use v5.44;
no warnings 'uninitialized';
sub f ($v) {
    my $m = $v =~ /x/;
    #: $v  Undef
    return defined $v ? 'd' : [];
}
my $got = f(undef);
#: $got  ArrayRef

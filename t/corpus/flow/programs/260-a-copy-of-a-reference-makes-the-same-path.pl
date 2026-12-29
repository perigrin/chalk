# a copy of a reference makes the same path
use v5.44;
sub set ($self) {
    my $s = $self;
    $self->{n} = 5;
    $s->{n} = [];
    #: $self->{n}  ArrayRef
    return;
}
set({});

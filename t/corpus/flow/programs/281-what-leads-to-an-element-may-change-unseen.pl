# what leads to an element may change unseen
use v5.44;
eval { die { code => 5 } };
my $got = 1;
if (!ref $@->{code}) {
    eval { die { code => [] } };
    $got = $@->{code};
}
#: $got  Scalar

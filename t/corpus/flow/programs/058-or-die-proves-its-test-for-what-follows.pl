# or die proves its test for what follows
# runs: | 1
use v5.44;
my $x = @ARGV ? [] : undef;
eval {
    defined $x or die "none\n";
    #: $x  ArrayRef
};
#: $x  ArrayRef | Undef

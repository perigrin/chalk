# a dereference that came back proves its reference
# runs: | 1
use v5.44;
my $r = @ARGV ? [1] : undef;
my $f = @ARGV ? sub { return 1 } : undef;
eval {
    my @copy = @$r;
    #: $r  ArrayRef
    $f->();
    #: $f  CodeRef
    1;
};
#: $r  ArrayRef | Undef

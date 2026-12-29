# a test narrows an element
# runs: | 1
use v5.44;
my %h = (id => @ARGV ? 1 : undef);
if (defined $h{id}) {
    my $id = $h{id};
    #: $id  Int
}
my $copy = $h{id};
if (defined $copy) {
    #: $copy  Int
}

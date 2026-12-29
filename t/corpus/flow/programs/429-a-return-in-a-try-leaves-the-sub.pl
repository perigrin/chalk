# a return in a try leaves the sub
# runs: | 1
use v5.44;
use feature 'try';
sub f { die "no\n" if @ARGV; return }
sub g {
    try { f(); return [] }
    catch ($e) { return 1 }
    return 'never';
}
my $x = g();
#: $x  ArrayRef | Int

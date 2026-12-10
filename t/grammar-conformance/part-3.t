# ABOUTME: Grammar conformance, part 3 of 4 of lib/'s .pm files (t/grammar-conformance/harness.pl):
# ABOUTME: four files so the gates parse lib/ on four cores, not one file on one core for 40 minutes.
use 5.42.0;
our ( $PART, $PARTS ) = ( 3, 4 );
my $h = './t/grammar-conformance/harness.pl';
-f $h or die "$h is missing";
do $h;
die $@ if $@;

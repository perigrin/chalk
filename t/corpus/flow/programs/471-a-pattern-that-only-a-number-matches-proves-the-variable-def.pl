# a pattern that only a number matches proves the variable defined
# runs: | 12 | ab
use v5.44;
my $x = $ARGV[0];
{
    no warnings 'uninitialized';
    if ( $x =~ /^[0-9]+$/ ) {
        #: $x  Str
        my $twice = $x * 2;
    }
}

# ABOUTME: Splits lib/'s .pm files into N parts of near-equal bytes, so the grammar-conformance
# ABOUTME: harness runs as N test files in parallel instead of one 40-minute file on one core.
package Chalk::Test::ConformanceParts;
use 5.42.0;
use File::Find ();
use Exporter 'import';
our @EXPORT_OK = qw(lib_pm_files part_files);

# Every .pm under lib/ (hidden paths left out), sorted.
sub lib_pm_files () {
    my @pm;
    File::Find::find(
        sub {
            return unless /\.pm$/;
            return if $File::Find::name =~ m{/\..};
            push @pm, $File::Find::name;
        },
        'lib',
    );
    return sort @pm;
}

# Part $part (1-based) of $parts: largest file first, each to the part with
# the fewest bytes so far (the lowest-numbered on a tie). Sorted by name.
sub part_files ( $part, $parts ) {
    my @load = (0) x $parts;
    my @mine;
    for my $f ( sort { -s $b <=> -s $a || $a cmp $b } lib_pm_files() ) {
        my ($to) = sort { $load[$a] <=> $load[$b] || $a <=> $b } 0 .. $parts - 1;
        $load[$to] += -s $f;
        push @mine, $f if $to == $part - 1;
    }
    return sort @mine;
}

1;

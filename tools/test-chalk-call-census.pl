#!/usr/bin/perl
# ABOUTME: Every way chalk's t/**.t files call Test::Chalk -- function, argument position, the
# ABOUTME: argument's kind -- counted, with one example each: writes t/data/test-chalk-call-shapes.tsv.
#
#   perl -Ilib -It/lib tools/test-chalk-call-census.pl
#
# Each file is compiled (perl -c) with Chalk::CodeGen::Harness::TestChalkCensus
# loaded, whose CHECK block prints a line per call. Read by
# t/bootstrap/ir/test-chalk-every-call-shape-compiles.t, which needs a program
# for each kind: rerun this when t/ changes, then that test.
use v5.42.0;
use Chalk::CodeGen::Harness::SelfHost qw(test_files);

my ( %calls, %example );
for my $file ( test_files() ) {
    for (qx($^X -Ilib -It/lib -MChalk::CodeGen::Harness::TestChalkCensus -c $file 2>&1 </dev/null)) {
        next unless my ( $func, $shapes, $at ) = /^TC\t(\w+)\t(\S+)\t(\S+)$/;
        my @k = split /,/, $shapes;
        for my $pos ( 1 .. @k ) {
            my $key = join "\t", $func, ( $k[0] eq '-' ? 1 : $pos ), $k[ $pos - 1 ];
            $calls{$key}++;
            $example{$key} //= $at;
        }
    }
}
open my $out, '>', 't/data/test-chalk-call-shapes.tsv' or die $!;
print $out <<'HEAD';
# Every way chalk's t/**.t files call Test::Chalk: function, argument position, the argument's kind,
# how many calls, one example. Written by tools/test-chalk-call-census.pl; read by
# t/bootstrap/ir/test-chalk-every-call-shape-compiles.t.
# function	position	kind	calls	example
HEAD
for my $key ( sort { my @x = split /\t/, $a; my @y = split /\t/, $b; $x[0] cmp $y[0] || $x[1] <=> $y[1] || $calls{$b} <=> $calls{$a} || $x[2] cmp $y[2] } keys %calls ) {
    print $out join( "\t", $key, $calls{$key}, $example{$key} ), "\n";
}

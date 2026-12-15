#!/usr/bin/perl
# ABOUTME: The self-host ratchet: chalk's own t/ files compiled by chalk (B::SoN -> T2 -> lli),
# ABOUTME: each one's TAP against perl's; fails when a file the baseline passes no longer does.
#
#   PERL5_SON_LIB=... perl -Ilib -It/lib tools/self-host.pl [--jobs N] [--all] [--update] [FILE ...]
#   perl -Ilib -It/lib tools/self-host.pl --next [N]
#
# With no --all it runs the baseline's passing files and the FILEs named: a
# gain is a named FILE that now passes. --all runs every ratchet file (t/bootstrap/ir for now);
# --update then rewrites t/data/self-host-baseline.tsv. --next lists the
# failing files by blocker, the one most files share first, each
# blocker's fastest file first (files blocked, seconds, file, stage, why).
# A run starts the files the last baseline took longest on. Exit 1 when a
# file the baseline passes no longer does.
use v5.42.0;
use Getopt::Long;
use Chalk::Test::Temp;
use Chalk::CodeGen::Harness::SelfHost qw(ratchet_files run_one cache_dir work_list run_order compare read_baseline write_baseline);

die "self-host: the reference perl is 5.44; this is $^V ($^X)\n" unless $^V ge v5.44.0;
my ( $jobs, $all, $update, $next ) = ( 2, 0, 0, undef );
GetOptions( 'jobs=i' => \$jobs, 'all' => \$all, 'update' => \$update, 'next:i' => \$next )
    or die "usage: $0 [--jobs N] [--all] [--update] [--next [N]] [FILE ...]\n";
my $base = read_baseline();

if ( defined $next ) {
    my @fail = work_list($base);
    my %n;
    $n{"$base->{$_}[0]\t$base->{$_}[1]"}++ for @fail;
    say join "\t", $n{"$base->{$_}[0]\t$base->{$_}[1]"}, $base->{$_}[3], $_, $base->{$_}[0], $base->{$_}[1] for grep {defined} @fail[ 0 .. ( $next || 10 ) - 1 ];
    exit 0;
}
die "--update needs --all: the baseline is every ratchet file\n" if $update && !$all;

my @files = $all ? ratchet_files() : do {
    my %f = map { $_ => 1 } @ARGV, grep { $base->{$_}[0] eq 'TAP_SAME' } keys %$base;
    sort keys %f;
};
my $dir = Chalk::Test::Temp->dir;
my ( %res, %kid );
cache_dir();    # made (and the old producers' wires removed) once, before the children
my @todo = run_order( \@files, $base );
while ( @todo || %kid ) {
    while ( @todo && keys %kid < $jobs ) {
        my $f = shift @todo;
        my $out = "$dir/" . ( $f =~ s{\W}{_}gr ) . '.res';
        my $pid = fork // die "fork: $!";
        if ( !$pid ) {
            my $r = run_one( $f, $dir );
            open my $o, '>', $out or die $!;
            print $o join( "\t", $r->@[ 0 .. 3 ] ), "\n";
            close $o;
            exit 0;
        }
        $kid{$pid} = [ $f, $out ];
    }
    my $pid = wait;
    my ( $f, $out ) = ( delete $kid{$pid} // next )->@*;
    open my $h, '<', $out or do { $res{$f} = [ 'DIED', "exit $?", -1, -1 ]; next };
    chomp( my $l = <$h> // '' );
    $res{$f} = [ split /\t/, $l, 4 ];
    say join "\t", $f, $res{$f}->@[ 0, 1 ];
}

my $c = compare( $base, \%res );
say "PASSES=$c->{passes} GAINED=", scalar $c->{gained}->@*, " LOST=", scalar $c->{lost}->@*;
say "gained: $_" for $c->{gained}->@*;
say "LOST: $_ ($res{$_}[0]: $res{$_}[1])" for $c->{lost}->@*;
write_baseline( \%res ) if $update;
exit( $c->{lost}->@* ? 1 : 0 );

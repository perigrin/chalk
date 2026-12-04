# ABOUTME: A foreach, map, grep or call item -- `$a[$#a]`, a slice, `%h`, a ?: of @a -- aliases the aggregate's own: a store through it is
# ABOUTME: seen by a later read of the array -- perl's answer or a refusal by name. B::SoN -> chalk -> lli.
use 5.42.0;
use lib 'lib', 't/lib';
use Test::Chalk;
use File::Temp qw(tempfile);
use Chalk::CodeGen::Harness::AuditProbe qw(run_probe);

my $SON = $ENV{PERL5_SON_LIB} // "$ENV{HOME}/dev/perl5-son/lib";
plan skip_all => "perl5-son not found at $SON (set PERL5_SON_LIB)" unless -f "$SON/B/SoN.pm";

# Eighth final audit, R4: `$_++ for $a[$#a]; print "@a"` printed `1 2 3` for
# perl's `1 2 4`: the later read flattened @a as first built.
sub verdict ($src) {
    my ( $fh, $pl ) = tempfile( SUFFIX => '.pl', UNLINK => 1 );
    print $fh $src;
    close $fh;
    return run_probe($pl);
}

for my $src (
    q{my @a = (1, 2, 3); $_++ for $a[$#a]; print "@a\n";},                       # trs043
    q{my @a = (1, 2, 3); $_++ for $a[@a - 1]; print "@a\n";},                    # trs045
    q{my @a = (1, 2, 3); for my $e ($a[$#a]) { $e = 0 } print "@a\n";},          # trs051
    q{my @a = (1, 2, 3); my @m = map { $_ *= 2 } $a[$#a]; print "@a\n";},       # trs055
    q{my @a = (1, 2, 3); s/3/X/ for $a[$#a]; print "@a\n";},                     # trs056
    q{my @a = (1, 2, 3); my $i = $#a; $_++ for $a[$i]; print "@a\n";},
    q{my @a = (1, 2, 3); sub set { $_[0] = 9 } set(@a[0 .. $#a]); print "@a\n";},          # trs066
    q{my %h = (a => 1); my @m = map { $_ *= 2 } %h; print join(",", %h), "\n";},         # trs073
    q{my %h = (a => 1); my @m = grep { $_++ } %h; print join(",", %h), "\n";},           # trs074
    q{my $h = {a => 1}; my @m = map { $_ *= 2 } %$h; print join(",", %$h), "\n";},     # trs081
    q{my @a = (1, 2, 3); my $c = 1; my @m = map { $_ *= 2 } $c ? @a : (); print "@a\n";},  # trs082
    q{my @a = (1, 2, 3); my @m = grep { $_++ } @a ? @a : (); print "@a\n";},           # trs091
    q{my $x = 1; $_ .= "!" for (($x += 1) *= 2); print "|$x\n";},                           # trb764
    q{my $x = 1; my @m = map { $_ .= "!" } (($x = 1) *= 2); print "|$x\n";},
) {
    my ( $v, $why ) = verdict($src)->@*;
    ok( $v eq 'SAME' || $v eq 'REFUSED' && $why =~ /\S/, "perl's answer or a refusal by name: $src" ) or diag "$v $why";
}

done_testing;

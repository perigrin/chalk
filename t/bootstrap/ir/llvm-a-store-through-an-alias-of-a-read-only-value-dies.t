# ABOUTME: A foreach, map or call that writes through its alias of perl's immortal yes/no/undef (what defined,
# ABOUTME: !, ==, exists, ref, a match push) dies in perl: perl's answer. B::SoN -> chalk -> lli.
use 5.42.0;
use lib 'lib', 't/lib';
use Test::Chalk;
use File::Temp qw(tempfile);
use Chalk::CodeGen::Harness::AuditProbe qw(run_probe);

my $SON = $ENV{PERL5_SON_LIB} // "$ENV{HOME}/dev/perl5-son/lib";
plan skip_all => "perl5-son not found at $SON (set PERL5_SON_LIB)" unless -f "$SON/B/SoN.pm";

# Eighth final audit, R3: `$_++ for defined $x` dies in perl ("Modification
# of a read-only value attempted") and chalk printed `alive`: the wire has no
# word for read-only, and the value is a store to a list of a value.
sub verdict ($src) {
    my ( $fh, $pl ) = tempfile( SUFFIX => '.pl', UNLINK => 1 );
    print $fh $src;
    close $fh;
    return run_probe($pl);
}

for my $src (
    q{my $x = 1; $_++ for defined $x; print "alive\n";},                                     # trs001
    q{my $x = 1; for (!$x) { $_ = 5 } print "alive\n";},                                     # trs003
    q{my $x = 1; for (!!$x) { $_ .= "a" } print "alive\n";},                                 # trs004
    q{my $x = 1; for ($x == 1) { $_++ } print "alive\n";},                                   # trs005
    q{my $x = 1; for ($x eq "1") { $_++ } print "alive\n";},                                 # trs006
    q{my @a = (1); for (exists $a[0]) { $_++ } print "alive\n";},                            # trs008
    q{my $x = "a"; for (ref $x) { $_ .= "a" } print "alive\n";},                             # trs010
    q{sub set { $_[0] = 9 } set(defined(1)); print "alive\n";},                              # trs027
    q{sub set { $_[0] = 9 } my $x = 1; set($x == 1); print "alive\n";},                      # trs029
    q{my $x = 1; $_ .= "!" for ($x =~ s/1/7/); print "|$x\n";},                              # trb566
    q{my $x = 1; sub set { $_[0] = "S" } set(($x =~ s/1/7/)); print "|$x\n";},               # trb567
    q{my $x = 1; my @m = map { $_++ } defined $x; print "alive\n";},
    q{my $x = 1; for my $e (wantarray) { $e = 1 } print "alive\n";},
    q{my $x = 1; $_++ for wantarray; print "alive\n";},
    q{my $x = 1; sub set { return unless @_; $_[0] = 9 } set(exists $h{a}); print "alive\n";},
    q{my $x = 1; print "[", join(",", map { $_ // "u" } defined $x), "]"; $_++ for defined $x; print "alive\n";},
    # (nothing writes the alias, or the value is a new one)
    q{my $x = 1; print "$_\n" for defined $x;},
    q{my $x = 1; for ($x <=> 1) { $_++; print "$_\n" }},
    q{my $r = [1]; $_ .= "!" for ref $r; print "@$r\n";},                                       # trk1574 shape
    q{my $r = [1]; sub set { $_[0] = 9 } set(ref $r); print "@$r\n";},
    q{my $r = 1; sub set { $_[0] = 9 } set(ref $r); print "alive\n";},
    q{my $x = "aa"; $_++ for ($x =~ s/a/b/g); print "$x\n";},
) {
    my ( $v, $why ) = verdict($src)->@*;
    is( $v, 'SAME', "perl's answer: $src" ) or diag $why;
}
# (a match's yes as an item -- its captures in list context are new
# scalars, and `scalar(...)` is an item the walk has no place for: perl's
# answer or a refusal by name)
for my $src (
    q{my $x = 1; for my $e ($x =~ /1/) { $e = 1 } print "alive\n";},
    q{my $x = 1; for my $e (scalar($x =~ /1/)) { $e = 1 } print "alive\n";},
) {
    my ( $v, $why ) = verdict($src)->@*;
    ok( $v eq 'SAME' || $v eq 'REFUSED' && $why =~ /\S/, "perl's answer or a refusal by name: $src" ) or diag "$v $why";
}

done_testing;

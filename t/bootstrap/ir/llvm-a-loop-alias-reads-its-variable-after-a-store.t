# ABOUTME: A foreach, map or grep alias of a variable or element reads it as it is when read, after the body
# ABOUTME: stored it by its name -- perl's answer or a refusal by name. B::SoN -> chalk -> lli.
use 5.42.0;
use lib 'lib', 't/lib';
use Test::Chalk;
use File::Temp qw(tempfile);
use Chalk::CodeGen::Harness::AuditProbe qw(run_probe);

my $SON = $ENV{PERL5_SON_LIB} // "$ENV{HOME}/dev/perl5-son/lib";
plan skip_all => "perl5-son not found at $SON (set PERL5_SON_LIB)" unless -f "$SON/B/SoN.pm";

# Eighth final audit, R5: `for my $e ($x) { $x .= "a"; print "$e" }` printed
# `1` for perl's `1a`: the iterator was bound to the value read at entry.
sub verdict ($src) {
    my ( $fh, $pl ) = tempfile( SUFFIX => '.pl', UNLINK => 1 );
    print $fh $src;
    close $fh;
    return run_probe($pl);
}

for my $src (
    q{my $x = 1; for my $e ($x) { $x .= "a"; print "$e\n" }},                                   # trs095
    q{my $x = 1; for my $e ($x) { $x = $x . "a"; print "$e\n" }},                               # trs099
    q{my $x = 1; for my $e ($x, 2) { $x .= "a"; print "$e," } print "\n";},                     # trs104
    q{my $x = 1; my $y = 2; for my $e ($x, $y) { $y .= "a"; print "$e," } print "\n";},         # trs105
    q{my $x = 1; for ($x) { $x .= "a"; print $_ // "u", "\n" }},                                # trf080
    q{my $x = "ab"; for my $e ($x) { $x =~ s/a/z/; print $e // "u", "\n" }},                    # trf123
    q{my $x = "ab"; for my $e ($x) { $x =~ tr/a/z/; print $e // "u", "\n" }},                   # trf137
    q{my $x = 1; for my $e ($x) { $x = $x + 1 for 1 .. 3; print $e // "u", "\n" }},             # trf886
    q{my %x = (k => 1); for my $e ($x{k}) { $x{k} = 9; print "$e\n" }},                         # trs112
    q{my %x = (k => 1); for my $e ($x{k}) { $x{k}++; print "$e\n" }},                           # trs113
    q{my %x = (k => 1); for my $e (values %x) { $x{k} = 9; print "$e\n" }},                     # trs115
    q{my $x = {k => 1}; for my $e ($x->{k}) { $x->{k} = 9; print "$e\n" }},                     # trs118
    q{my $x = {k => 1}; for my $e (values %$x) { $x->{k} = 9; print "$e\n" }},                  # trs119
    q{my $x = 1; for my $e ($x) { $x .= "a"; $x .= "b"; print "$e\n" } print "$x\n";},          # trs122
    q{my $x = "a"; my $k = 1; sub c { $x = 9; "c" } for my $e ($k ? $x : "d") { c(); print $e // "u", "\n" }},  # trc196
    q{my $x = "a"; my $k = 1; sub c { $x = 9; "c" } print join(",", map { c(); $_ // "u" } $k ? $x : "d"), "\n";},  # trc197
    q{my @a = (1, 2, 3); my $c = 1; for ($c ? @a : ()) { $a[0] = 6; print "[$_]" } print "\n";},  # trk0354
    q{my @a = (1, 2, 3); for (@a = (7, 8)) { $a[0] = 6; print "[$_]" } print "\n";},           # trk0642
    q{my @a = (1, 2, 3); my $r = [1]; for ((@a, @$r)) { $a[0] = 6; print "[$_]" } print "\n";},  # trk1200
) {
    my ( $v, $why ) = verdict($src)->@*;
    ok( $v eq 'SAME' || $v eq 'REFUSED' && $why =~ /\S/, "perl's answer or a refusal by name: $src" ) or diag "$v $why";
}
# (perl's answer today, kept)
for my $src (
    q{my @a = (1, 2); for my $e (@a) { $a[1] = 9; print "$e\n" }},
    q{my @a = (1, 2); for my $e ($a[1]) { $a[1] = 9; print "$e\n" }},
    q{my $x = 1; my $y = 1; for my $e ($x) { $y .= "a"; print "$e\n" }},
    q{my $x = "ab"; print join(",", map { $x =~ s/a/z/; $_ // "u" } $x), "\n";},   # trf120: a map's $_ is read where read
    q{my %x = (k => 1); for (values %x) { $x{k} = 9; print "$_\n" }},          # trs116: so is a foreach's
    q{my %x = (k => 1); for my $e ($x{k}) { print "$e\n" }},
) {
    my ( $v, $why ) = verdict($src)->@*;
    is( $v, 'SAME', "perl's answer: $src" ) or diag $why;
}

done_testing;

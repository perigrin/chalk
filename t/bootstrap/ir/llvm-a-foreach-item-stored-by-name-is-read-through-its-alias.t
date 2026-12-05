# ABOUTME: A foreach over a variable or an element its body stores by name reads it through perl's alias:
# ABOUTME: the iterator is the item as it then is. B::SoN -> chalk -> lli == perl.
use 5.42.0;
use lib 'lib', 't/lib';
use Test::Chalk;
use File::Temp qw(tempfile);
use Chalk::CodeGen::Harness::AuditProbe qw(run_probe);

my $SON = $ENV{PERL5_SON_LIB} // "$ENV{HOME}/dev/perl5-son/lib";
plan skip_all => "perl5-son not found at $SON (set PERL5_SON_LIB)" unless -f "$SON/B/SoN.pm";

# Eighth final audit, R5: `for my $e ($x) { $x .= "a"; print $e }` printed
# `1` for perl's `1a` -- the walk bound the iterator to the value where the
# pass began. Refused since; perl's answer now.
sub verdict ($src) {
    my ( $fh, $pl ) = tempfile( SUFFIX => '.pl', UNLINK => 1 );
    print $fh $src;
    close $fh;
    return run_probe($pl);
}

my $G = q{my $x = 1; my $y = 2; my @a = (1, 2, 3); my %h = (a => 1, b => 2); my $r = [1, 2];};
for my $src (
    q{my $x = 1; for my $e ($x) { $x .= "a"; print $e // "u", "\n" }},                      # trf081
    q{my $x = "ab"; for my $e ($x) { $x =~ s/a/z/; print $e // "u", "\n" }},               # trf123
    q{my $x = "ab"; for my $e ($x) { $x =~ tr/a/z/; print $e // "u", "\n" }},              # trf137
    q{my %x = (k => 1); for my $e ($x{k}) { $x{k} = 9; print $e // "u", "\n" }},           # trf637
    q{my %x = (k => 1); for my $e ($x{k}) { $_++ for values %x; print $e // "u", "\n" }},  # trf665
    q{my $x = {k => 1}; for my $e ($x->{k}) { $x->{k} = 9; print $e // "u", "\n" }},       # trf762
    q{my $x = 1; for my $e ($x) { $x = $x + 1 for 1 .. 3; print $e // "u", "\n" }},        # trf886
    q{my $x = 1; for my $e ($x) { $x = $x . "a"; print "$e\n" }},                          # trs099
    q{my $x = 1; for my $e ($x, 2) { $x .= "a"; print "$e," } print "\n";},                # trs104
    q{my $x = 1; my $y = 2; for my $e ($x, $y) { $y .= "a"; print "$e," } print "\n";},    # trs105
    q{my %x = (k => 1); for my $e ($x{k}) { $x{k}++; print "$e\n" }},                      # trs113
    q{my $x = 1; for my $e ($x) { $x .= "a"; $x .= "b"; print "$e\n" } print "$x\n";},     # trs122
    q{my $x = 1; for ($x) { $x .= "a"; print $_ // "u", "\n" }},                           # trf080
    q{my $x = "ab"; for ($x) { $x =~ s/a/z/; print $_ // "u", "\n" }},                     # trf122
    q{my $x = "ab"; for ($x) { $x =~ tr/a/z/; print $_ // "u", "\n" }},                    # trf136
    q{my $x = 1; for ($x) { $x = $x + 1 for 1 .. 3; print $_ // "u", "\n" }},              # trf885
    q{my $x = 1; our $e; for $e ($x) { $x .= "a"; print "$e\n" }},
    q{my $x = 1; for my $e ($x) { $e .= "b"; $x .= "a"; print "$e\n" } print "$x\n";},
    qq{$G for (\$x ? \@a : ()) { \$x = 6; \$a[0] = 6; print "[\$_]" } print "\@a\\n";},       # trk0354
    qq{$G for (\@a = (7, 8)) { \$x = 6; \$a[0] = 6; print "[\$_]" } print "\@a\\n";},         # trk0642
    qq{$G for ((\@a, \@\$r)) { \$x = 6; \$a[0] = 6; print "[\$_]" } print "\@a\\n";},         # trk1200
    q{my %x = (k => 1); for my $e (values %x) { $x{k} = 9; print $e // "u", "\n" }},               # trf679
    q{my $x = {k => 1}; for my $e (values %$x) { $x->{k} = 9; print "$e\n" }},                      # trs119
    q{my %x = (k => 1); for my $e (values %x) { $x{k} = 9; $e .= "a"; print "$e\n" } print $x{k}, "\n";},
    q{my $x = "a"; my $k = 1; sub c { $x = 9; "c" } for my $e ($k ? $x : "d") { c(); print $e // "u", "\n" }},     # trc196
    q{my $x = "a"; my $k = 1; sub c { $x = 9; "c" } print join(",", map { c(); $_ // "u" } $k ? $x : "d"), "\n";},  # trc197
    q{my $x = "a"; my $k = 1; for my $e ($k ? $x : "d") { $x = 9; print $e // "u", "\n" }},
    q{my $x = "a"; my $y = "b"; my $k = 1; for my $e ($k ? $x : $y) { $x = 9; $y = 8; print $e // "u", "\n" }},
    q{my $x = "a"; my $k = 1; for ($k ? $x : "d") { $x = 9; print $_ // "u", "\n" }},
    q{my $x = "a"; my $k = 1; print join(",", grep { $x = 9; $_ } $k ? $x : "d"), "\n";},
    q{my $x = "a"; my $k = 1; sub g { $_[0] = 9 } g($k ? $x : "d"); print "$x\n";},
    q{my $x = "a"; my $k = 1; sub h { print "$_[0]\n" } h($k ? 1 : 2); h($k ? $x . "b" : 2);},
) {
    my ( $v, $why ) = verdict($src)->@*;
    is( $v, 'SAME', "perl's answer: $src" ) or diag $why;
}
# (perl's answer or a refusal by name: never another answer)
for my $src (
    q{my $x = 1; for ($x, 2) { $x .= "a"; $_ .= "b"; print "$_," } print "$x\n";},
    q{my @a = (1, 2); my $r = [3]; for my $e ((@a, @$r)) { $a[0] = 6; print "[$e]" } print "@a\n";},
    q{my @a = (1, 2); my $c = 1; for my $e ($c ? @a : ()) { $a[1] = 6; print "[$e]" } print "@a\n";},
    q{my $x = 1; sub g { print "$_[0]\n" } for my $e ($x) { $x .= "a"; g($e) }},
    q{my %x = (k => 1); for my $e (values %x) { delete $x{k}; $x{j} = 2; print $e // "u", "\n" }},
    q{my $x = "a"; my $k = 1; for my $e ($k ? $x : "d") { $e = 7; print "$x\n" }},
    q{my $x = "a"; my $k = 1; print join(",", map { $x .= 9; $_ .= "!"; $_ } $k ? $x : "d"), " $x\n";},
    q{our $y = 1; for ($y) { $y .= "a"; print "$_\n" }},
) {
    my ( $v, $why ) = verdict($src)->@*;
    ok( $v eq 'SAME' || $v eq 'REFUSED' && $why =~ /\S/, "perl's answer or a refusal by name: $src" ) or diag "$v $why";
}

done_testing;

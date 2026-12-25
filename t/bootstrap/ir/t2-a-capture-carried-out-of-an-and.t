# ABOUTME: `if ($c && $s =~ /(a)/) { $1 }` built as a branch: the groups of the match, read where it is known to have
# ABOUTME: succeeded.
use 5.42.0;
use lib 'lib', 't/lib';
use Test::Chalk;
use Chalk::Test::Temp;

my $SON = $ENV{PERL5_SON_LIB} // "$ENV{HOME}/dev/perl5-son/lib";
plan skip_all => "perl5-son not found at $SON (set PERL5_SON_LIB)" unless -f "$SON/B/SoN.pm";
use Chalk::CodeGen::Harness::LLI;
Chalk::CodeGen::Harness::LLI->lli;
use Chalk::CodeGen::Harness::TapDiff ();

sub tap ($src) {
    my ( $fh, $pl ) = Chalk::Test::Temp->file('.pl');
    print $fh "use v5.42; use experimental 'class'; no warnings; $src\n"; close $fh;
    return Chalk::CodeGen::Harness::TapDiff->compare($pl);
}

for my $src (
    <<'PL',
my $ev = eval { die "x\n" if @ARGV; 1 };
sub f ($c, $s) { if ($c eq "{" && $s =~ /\A\{(\d+)(,(\d*))?\}/) { my ($min, $max) = ($1, defined $2 ? (length($3 // "") ? $3 : undef) : $1); return "$min-" . ($max // "u") } return "n" } print join " ", f("{", "{3}"), f("{", "{3,}"), f("{", "{3,5}"), f("{", "x"), f("a", "{3}");

PL
    q{my $ev = eval { die "x\n" if @ARGV; 1 };
sub f ($c, $s) { my $r = "n"; if ($c && $s =~ /(b)|(c)/) { $r = $1 // "u"; $r .= $2 // "v" } return $r } print join " ", f(1, "abc"), f(1, "c"), f(1, "x"), f(0, "b");
},
    q{my $ev = eval { die "x\n" if @ARGV; 1 };
sub f ($c, $s) { my $r = $c && $s =~ /(b)/ ? "<$1>" : "none"; return $r } print join " ", f(1, "abc"), f(1, "x"), f(0, "b");
},
    <<'PL',
my $ev = eval { die "x\n" if @ARGV; 1 };
sub f ($st) { my $c = $st->{c}[0]; my ($min, $max); if ($c eq "*") { ($min, $max) = (0, undef); $st->{i}++ } elsif ($c eq "{" && (join "", $st->{c}->@[0 .. $st->{c}->$#*]) =~ /\A\{[ \t]*(?:(\d+)[ \t]*(,[ \t]*(\d*))?|,[ \t]*(\d+))[ \t]*\}/) { ($min, $max) = defined $4 ? (0, $4) : ($1, defined $2 ? (length($3 // "") ? $3 : undef) : $1); die "bad\n" if defined $max && $max < $min; $st->{i} += 5; } else { return "n" } return "$min-" . ($max // "u") . ";$st->{i}" } sub g ($s) { return eval { f($s) } // $@ } my $i = 0; for my $s ("*", "{3}", "{3,}", "{3,5}", "{,8}", "{x", "a", "{5,3}") { print g({ c => [split //, $s], i => 1 }), " " }

PL
    q{my $ev = eval { die "x\n" if @ARGV; 1 };
sub f ($x, $y) { $y =~ /(.)$/ or return "n"; if ($x) { if ($x =~ /b/) { $y .= "1" } } return $1 // "u" } print f("abc", "xyz"), f("ac", "xyz"), f("", "xyz"), "\n";
},
) { my $r = tap($src); is $r->{verdict}, 'SAME', $src or diag $r->{why} // explain $r; }

done_testing;

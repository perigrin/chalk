# ABOUTME: `$&` is group 0 of the last match, read as `$1` is: after an if, in a loop of /gc matches, in a
# ABOUTME: replacement, and carried out of an `&&`.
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
    q{use v5.42; my $s = "foo123bar"; my $e = eval { die "x\n" if @ARGV; 1 }; if ($s =~ /[0-9]+/) { say length $&; say "[$&]" } 
},
    q{use v5.42; my $e = eval { die "x\n" if @ARGV; 1 }; my $s = "a1b22"; my $i = 0; pos($s) = 0; while ($s =~ /\G[a-z][0-9]+/gc) { $i += length($&); print "<$&>" } say " $i"; say "none" unless $s =~ /zz/;
},
    <<'PL',
my $e = eval { die "x\n" if @ARGV; 1 }; sub q1 ($st) { my $c = $st->{c}[$st->{i}]; my ($min, $max); if ($c eq "+") { ($min, $max) = (1, undef); $st->{i}++ } elsif ($c eq "{" && (join "", $st->{c}->@[ $st->{i} .. $st->{c}->$#* ]) =~ /\A\{(\d+)(,(\d*))?\}/) { ($min, $max) = ($1, defined $2 ? $3 : $1); die "m<n\n" if length $max && $max < $min; $st->{i} += length $&; } else { return "-" } return "$min:" . ($max // "u") . ":$st->{i}" } for my $s ("{2,5}z", "{3}", "+", "z", "{12,}") { print q1({ c => [split //, $s], i => 0 }), " " }

PL
    q{my $e = eval { die "x\n" if @ARGV; 1 }; sub f ($s) { (my $t = $s) =~ s/[0-9]+/<$&>/; return $t } print f("a1b22"), f("z"), "\n";
},
    q{sub f ($s, $c) { if ($c && $s =~ /(b)+/) { return "$&$1" } return "-" } print f("abbc", 1), f("abbc", 0), f("a", 1), "\n";
},
) { my $r = tap($src); is $r->{verdict}, 'SAME', $src or diag $r->{why} // explain $r; }

done_testing;

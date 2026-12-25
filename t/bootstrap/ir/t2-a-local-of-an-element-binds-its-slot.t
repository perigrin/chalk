# ABOUTME: `local $h{a} = 5` puts a new scalar in the element's slot, and each way out, a die's too, puts the old one back:
# ABOUTME: a reference keeps the scalar it was taken of; an element there was none of is taken out.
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
    q{use v5.42;
my %h = (a => 1);
sub inner ($n) { die "no\n" if $n > 1; return $h{a} }
sub f ($n) { local $h{a} = $n; return inner($n) + 1 }
my $x = eval { f(1) } // 'died';
my $y = eval { f(2) } // 'died';
print "$x $y $h{a}\n";
},
    q{use v5.42;
my %h = (a => 1);
sub inner ($n) { die "no\n" if $n > 1; return $h{a} . (exists $h{b} ? "b" : "-") }
sub f ($n) { local $h{b} = 7; local $h{a} = $n; my $t = 0; for my $i (1 .. $n) { $t .= inner($i) } return $t }
for my $n (1, 2) { my $x = eval { f($n) } // "died"; print "$x ", join(",", map { "$_$h{$_}" } sort keys %h), "\n" }
},
    q{use v5.42;
sub in ($b) { die "x\n" if $b->{fn}{w}; return "ok" }
sub v ($b) { return do { local $b->{fn}{w} = 1; in($b) } }
my $b = { fn => { } }; my $r = eval { v($b) } // "died"; print "$r ", (exists $b->{fn}{w} ? "there" : "gone"), " ", in($b), "\n";
},
    q{use v5.42; my %h = (a => 1); my $r = \$h{a}; my $in;
sub look () { $in = \$h{a}; return "$h{a}$$r" }
sub f () { local $h{a} = 5; $$r = 7; my $s = look(); $h{a} = 6; return $s }
my $s = f(); $$in .= "x"; print "$s $h{a} $$r $$in\n";
},
    q{use v5.42; my %h; sub up ($k) { $h{$k} .= "u" } sub f ($c) { local $h{b} = 2 if $c; up("b"); return $h{b} } print f(0), f(1), f(0), " $h{b}\n"; my $e = eval { die "x\n" if @ARGV; 1 };
},
    q{use v5.42; my %h = (n => 0, d => 1); 
sub f ($k) { return "" if $k > 3; local $h{n} = $h{n} + 1; local $h{d} = $h{d} * 2 + $h{n}; my $x = f($k + 1); die "deep\n" if $k == 9; return "$h{n}:$h{d} $x" }
print f(1), "$h{n}$h{d}\n"; my $r = eval { f(9) } // "none"; print "$r\n"; my $q = \$h{n}; print f(2), "$$q\n";
},
    q{use v5.42; my $b = { fn => { memo => { a => 1 } } };
sub val ($b, $k) { die "gone\n" unless exists $b->{fn}{memo}{$k}; return $b->{fn}{memo}{$k}++ }
sub arm ($b, $k) { local $b->{fn}{memo} = { $b->{fn}{memo}->%*, c => 3 }; my $v = val($b, $k); $b->{fn} = { memo => { z => 9 } } if $k eq "c"; return $v }
for my $k (qw(a b c)) { my $r = eval { arm($b, $k) } // "died"; print "$k=$r ", join(",", map { "$_$b->{fn}{memo}{$_}" } sort keys $b->{fn}{memo}->%*), "\n" }
},
    q{use v5.42; my %h = (a => 1); sub f () { my $s = ""; for my $i (1 .. 4) { local $h{a} = $i if $i % 2; next if $i == 3; $s .= $h{a} } return $s . $h{a} } print f(), "\n"; my $r = \$h{a}; print $$r, "\n"; my $e = eval { 1 };
},
    q{use v5.42; my %h = (a => 1); my $r = \$h{a}; sub g () { exists $h{a} ? $h{a} : "none" } sub f () { delete local $h{a}; return g() } my $e = eval { f() }; print "$e $h{a} $$r\n"; sub k () { local $h{q}; return exists $h{q} ? "q" : "-" } print k(), (exists $h{q} ? 1 : 0), "\n";
},
    q{use v5.42; my %h = (a => 1); sub i ($n) { die "x\n" if $n > 1; $h{a} } sub f ($c, $n) { local $h{a} = $n if $c; return i($n) } print f(0, 1), f(1, 0), "\n";
},
    q{use v5.42; my $b = { fn => { depth => 2 } }; sub in ($b) { die "gone\n" if $b->{x}; return $b->{fn}{depth} } sub f ($b) { local $b->{fn}{depth} = ( $b->{fn}{depth} // 0 ) + 1; return in($b) } print f($b), $b->{fn}{depth}, "\n"; my $e = eval { die "x\n" if @ARGV; 1 };
},
    q{use v5.42; my $b = { fn => { depth => 2 } }; sub in ($b) { die "gone\n" if $b->{x}; return "$b->{fn}{depth}$b->{fn}{p}" } sub f ($b, $l) { local $b->{fn}{depth} = 5; local $b->{fn}{p} = $l->{pass}; return in($b) } print f($b, { pass => 7 }), $b->{fn}{depth}, "\n"; my $e = eval { die "x\n" if @ARGV; 1 };
},
    q{use v5.42; my $b = { fn => { depth => 2 } }; sub in ($b) { die "gone\n" if $b->{x}; return "$b->{fn}{depth}" } sub f ($b, $l) { my $r = 1; { local $b->{fn}{depth} = $l; $r = in($b) } return $r . $b->{fn}{depth} } print f($b, 7), $b->{fn}{depth}, "\n"; my $e = eval { die "x\n" if @ARGV; 1 };
},
) { my $r = tap($src); is $r->{verdict}, 'SAME', $src or diag $r->{why} // explain $r; }

done_testing;

# ABOUTME: print, say, close and eof on a handle a variable holds that is none (undef, a string, a reference to
# ABOUTME: something else) die with perl's message, caught by eval and by try; a good one works in either.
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
    print $fh $src; close $fh;
    return Chalk::CodeGen::Harness::TapDiff->compare($pl);
}

my $dir = Chalk::Test::Temp->dir;
my $long = 'n' x 40;
for my $src (
    # each op, of each value, caught by a try and by an eval
    ( map { my $do = $_; map {;
        "use v5.42; use experimental 'try'; sub t (\$h) { try { $do; print \"lived\\n\" } catch (\$e) { print \"caught: \$e\" } } t($_); print \"after\\n\";",
        "use v5.42; sub e (\$h) { my \$ok = eval { $do; 1 }; print \$ok ? \"lived\\n\" : \"caught: \$@\" } e($_); print \"after\\n\";",
    } 'undef', '[1]', '\1' } 'print $h "x"', 'say $h "x"', 'printf $h "%s", "x"', 'close $h', 'my $x = eof $h; print "[$x]"' ),
    # a string under strict refs, whole and cut at 32 characters; a number
    ( map {; "use v5.42; sub e (\$h) { eval { print \$h 'x'; 1 } or print \"caught: \$@\" } e($_);" } q{'nosuch'}, q{''}, 5, "'$long'" ),
    # a close or eof of undef without strict refs lives; a print does not
    q{sub f { my $h = shift; my $c = close $h; print $c ? "t" : "f", "\n"; my $e = eof $h; print $e ? "t" : "f", "\n"; eval { print $h "x"; 1 } or print "caught: $@" } f(undef);},
    # before the arguments run, a good one and a bad; a handle an argument changes is the one looked up
    ( map {; "use v5.42; our \$g; sub g { print '[g]'; return 'x' } sub p (\$h) { $_ return } eval { p(undef); 1 } or print \"caught: \$@\"; open my \$o, '>', 'D/g' or die; p(\$o); close \$o; print -s 'D/g', \"\\n\";" }
        'print $h g();', 'say $h "a", g();', 'printf $h "%s", g();', 'print $h g() for 1, 2;' ),
    q{use v5.42; my $f = "D/e$$"; open my $o, '>', $f or die; sub w ($h) { my $n = sub { $h = undef; return "z\n" }; print $h $n->(); print defined $h ? "still\n" : "gone\n"; return } w($o); close $o; print -s $f, "\n";},
    # not caught in the sub: on up to the eval around its call
    q{use v5.42; sub p ($h) { print $h "x"; print "no\n" } eval { p(undef); 1 } or print "caught: $@"; print "after\n";},
    # not caught at all
    q{use v5.42; sub p ($h) { print $h "x"; return 1 } print "before\n"; p(undef); print "no\n";},
    # a good handle, in a program with an eval and a try
    q{use v5.42; my $f = "D/a$$"; sub w ($h, $s) { print $h $s; return 1 } eval { open my $o, '>', $f or die; w($o, "one\n"); print $o "two\n"; close $o; 1 } or print "bad $@"; open my $i, '<', $f or die; my $l = <$i>; print $l; print eof $i ? "end\n" : "more\n"; close $i;},
    # closed, or open for reading: no die, and false
    q{use v5.42; no warnings; my $f = "D/b$$"; sub w ($h) { my $k = print $h "x"; print defined $k ? "k$k\n" : "undef\n"; return } eval { open my $o, '>', $f or die; close $o; w($o); 1 } or print $@; open my $i, '<', $f or die; w($i);},
    # one a sub, a closure and a loop print to
    q{use v5.42; my $f = "D/c$$"; open my $o, '>', $f or die; my $c = sub ($s) { print $o $s; return 1 }; sub put ($s) { print $o $s; return 1 } sub w ($h, $s) { print {$h} $s, "b"; return } $c->("abc\n"); put("de\n"); w($o, $_) for 1 .. 3; printf $o "%03d\n", 7; close $o; print -s $f, "\n";},
) { my $r = tap( ( $src =~ s{\bD/}{$dir/}gr ) . "\n" ); is $r->{verdict}, 'SAME', $src or diag $r->{why} // explain $r; }

done_testing;

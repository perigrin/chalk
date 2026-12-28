# ABOUTME: `.`, interpolation, join and the string comparisons take a character past 0xFF: a byte
# ABOUTME: string that meets a character string is upgraded, and the answer is a character string.
use 5.42.0;
use lib 'lib', 't/lib';
use Test::Chalk;
use Chalk::Test::Temp;

my $SON = $ENV{PERL5_SON_LIB} // "$ENV{HOME}/dev/perl5-son/lib";
plan skip_all => "perl5-son not found at $SON (set PERL5_SON_LIB)" unless -f "$SON/B/SoN.pm";
use Chalk::CodeGen::Harness::LLI;
Chalk::CodeGen::Harness::LLI->lli;
use Chalk::CodeGen::Harness::TapDiff ();

# (each prints through enc: a string's UTF-8 octets, which tell a byte string upgraded from one not)
for my $src (
    'print enc( f("\x{2014}") . "b" ), enc( "\xe9" . f("\x{2014}") ), "\n";',
    'my $s = f("\x{2014}"); my $e = f("\xe9"); print enc("<$e$s$e>"), "\n";',
    'my $s = f("\x{2014}"); $s .= f("\xe9"); $s .= "x"; print enc($s), "\n";',
    'print enc( join f("\xe9"), "a", f("\x{2014}"), 5 ), enc( join f("\x{2014}"), "\xe9", "b" ), "\n";',
    'my @l = ( f("\x{2014}"), "\xe9" ); print enc("@l"), "\n";',
    'my ( $s, $e ) = ( f("\x{2014}"), f("\xe9") ); print $s eq "\x{2014}" ? 1 : 0, $e eq "\xe9" ? 1 : 0, $s eq $e ? 1 : 0, $s gt $e ? 1 : 0, "z" lt $s ? 1 : 0, $e cmp $s, "\n";',
    # (the same characters, one string tagged and one not)
    'my $s = f("\xe9\x{2014}"); my $u = f("\xc3\xa9"); utf8::decode($u); my $e = f("\xe9"); print $u eq $e ? 1 : 0, $u cmp $e, $e lt "$u$s" ? 1 : 0, "\n";',
    # (one read back from where a string known to be one is kept)
    'my %h = ( f("\x{2014}") => 1 ); while ( my ( $k, $v ) = each %h ) { my $c = $k; print enc("$k!"), enc("$c?"), "\n" }',
    'my $s = "\x{2014}"; my $t = "$s."; $t = "$t," if f(1); my $u = ( my $w = "$t;" ); print enc($s), enc($t), enc($u), enc($w), "\n";',
    'my $n = f(undef); my $t = $n // "\x{2014}"; my $u = f(0) || "$t!"; my $w = f(1) && "$u?"; my $x = f(1) ? "$w<" : "b"; print enc($t), enc($u), enc($w), enc($x), "\n";',
    'my $s = ""; for my $c ( "a", "\x{2014}", "\xe9" ) { $s = $s . $c; $s .= "," } print enc($s), "\n"; my @l = map { "$_-" } "\x{2014}", 1; print enc( $l[0] ), enc( $l[1] ), "\n";',
    # (bytes stay bytes; a number, an undef-free reference and an object still stringify)
    'my $e = f("\xe9"); my $j = $e . $e; print length($j), " ", f(3) . f(0.5), " ", f(1e20) . "", " ", ( f([]) . "" ) =~ /\AARRAY/ ? 1 : 0, "\n";',
) {
    my ( $fh, $pl ) = Chalk::Test::Temp->file('.pl');
    print $fh "use v5.42; sub f (\$x) { return \$x } sub enc (\$s) { utf8::encode(\$s); return \$s }\n$src\n"; close $fh;
    my $r = Chalk::CodeGen::Harness::TapDiff->compare($pl);
    is $r->{verdict}, 'SAME', $src or diag $r->{why} // explain $r;
}

done_testing;

# ABOUTME: length, substr, index, ord, x and a regex count a string's characters (T2), one past 0xFF too.
# ABOUTME: Each is compared with perl's, its result printed as UTF-8 octets.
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
    'my $s = f("a\x{2014}\xe9b"); print length($s), length( f("\x{2014}") ), length( f("\xe9") ), length( f("") ), "\n";',
    'my $s = f("a\x{2014}\xe9b"); print enc( substr( $s, 1, 1 ) ), "|", enc( substr( $s, 2 ) ), "|", enc( substr( $s, -2, 1 ) ), "|", enc( substr( $s, 1, -1 ) ), "|", length( substr( $s, 0, 1 ) ), length( substr( $s, 4 ) ), "\n";',
    'my $s = f("a\x{2014}\xe9b"); my $o = substr( $s, 1, 2, f("\xe8x") ); print enc($o), enc($s), "\n"; my $e = f("a\xe9b"); substr( $e, 1, 1, f("\x{2014}") ); print enc($e), length($e), "\n";',
    'my $s = f("a\x{2014}\xe9b\x{2014}"); print join( ",", index( $s, "b" ), index( $s, f("\x{2014}") ), index( $s, f("\x{2014}"), 2 ), index( $s, f("\xe9") ), index( $s, "z" ), index( f("a\xe9"), f("\x{2014}") ), index( $s, "", 3 ), index( $s, "", 99 ) ), "\n";',
    'print join( ",", ord( f("\x{2014}") ), ord( f("\xe9") ), ord( f("\x{1F600}x") ), ord( f("\x{7ff}") ), ord( f("") ) ), "\n";',
    'print enc( f("\x{2014}-") x 3 ), enc( f("\xe9") x 2 ), "\n";',
    # (a regex: by character, its captures too)
    'for my $s ( f("\x{2014}"), f("\xe9"), f("a\x{2014}"), f("") ) { print $s =~ /[^\x00-\xff]/ ? 1 : 0, $s =~ /\A.\z/ ? 1 : 0, $s =~ /\x{e9}/ ? 1 : 0, $s =~ /\x{2014}/ ? 1 : 0, " " } print "\n";',
    'my $s = f("ab\x{2014}\xe9cd"); if ( $s =~ /b(.)(.)c/ ) { print enc($1), "|", enc($2), "|", enc($&), "\n" } my @w = $s =~ /([a-z]+)/g; print "@w\n"; my @p = split /\x{2014}/, $s; print enc( $p[0] ), enc( $p[1] ), scalar(@p), "\n";',
    'my $s = f("a\x{2014}b\x{2014}"); my $n = $s =~ s/\x{2014}/--/gr; print $n, "\n"; $s =~ s/b/\xe9/; print enc($s), "\n"; my $t = f("x.y"); $t =~ s/\./\x{2014}/; print enc($t), "\n";',
    'my $s = f("k\x{2014}=v"); my %h; $h{$1} = $2 if $s =~ /\A(.*?)=(.*)\z/; print enc($_), $h{$_}, "\n" for keys %h; my @c = map { ord } split //, $s; print "@c\n";',
) {
    my ( $fh, $pl ) = Chalk::Test::Temp->file('.pl');
    print $fh "use v5.42; sub f (\$x) { return \$x } sub enc (\$s) { utf8::encode(\$s); return \$s }\n$src\n"; close $fh;
    my $r = Chalk::CodeGen::Harness::TapDiff->compare($pl);
    is $r->{verdict}, 'SAME', $src or diag $r->{why} // explain $r;
}

done_testing;

# ABOUTME: A hash's key may hold characters past 0xFF (T2): stored, found, listed, sliced, deleted.
# ABOUTME: A key of the same characters is the same key, whether or not its string is tagged utf8.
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
    'my %h; $h{ f("\x{2014}") } = 1; $h{ f("\xe9") } = 2; print $h{"\x{2014}"}, $h{"\xe9"}, exists $h{ f("\x{2014}") } ? 1 : 0, exists $h{"\x{2015}"} ? 1 : 0, scalar( keys %h ), "\n";',
    # (one key: its string tagged, or not)
    'my $u = f("\xc3\xa9"); utf8::decode($u); my %h = ( $u => 1 ); $h{ f("\xe9") }++; print scalar( keys %h ), $h{$u}, "\n";',
    # (another string of the same octets is another key)
    'my %h; $h{ f("\x{2014}") } = 1; print exists $h{ f("\xe2\x80\x94") } ? 1 : 0; $h{ f("\xe2\x80\x94") } = 2; print scalar( keys %h ), $h{"\x{2014}"}, "\n";',
    'my $h = { f("\x{2014}") => 1, a => 2, f("\xe9") => 3 }; print enc($_), $h->{$_}, " " for sort keys $h->%*; print "\n";',
    'my %h = map { ( $_ => $_ eq "b" ? 1 : 2 ) } f("\x{2014}"), "b"; my @v = @h{ f("\x{2014}"), "b" }; print "@v", "\n";',
    'my %h = ( f("\x{2014}") => 1, b => 2 ); my $d = delete $h{ f("\x{2014}") }; print $d, join( ",", keys %h ), "\n";',
    'my %h = ( f("\x{2014}") => 1, b => 2 ); my %g = %h; my $r = \$h{ f("\x{2014}") }; $$r = 7; print $h{"\x{2014}"}, $g{"\x{2014}"}, "\n"; my $d = f("\x{2014}"); delete @g{ $d, "b" }; print scalar( keys %g ), "\n";',
    'our %p = ( f("\x{2014}") => 1 ); sub g { return $p{"\x{2014}"} } { local $p{ f("\x{2014}") } = 5; print g() } print g(), "\n";',
    'my %h; push $h{ f("\x{2014}") }->@*, 1, 2; $h{ f("\x{2014}") }->[2] = 3; my ($k) = keys %h; print enc($k), "@{ $h{$k} }", "\n";',
    # (an element handed to a call: read, stored, made there, referred to)
    'sub g ($x) { print $x // "undef", "\n" } my %h = ( f("\x{2014}") => 5 ); g( $h{ f("\x{2014}") } ); g( $h{ f("\x{2015}") } ); print scalar( keys %h ), "\n";',
    'sub w { $_[0] = 7; return } my %h = ( f("\x{2014}") => 5 ); my $r = \%h; w( $h{ f("\x{2014}") } ); w( $r->{ f("\x{2015}") } ); print $h{"\x{2014}"}, $h{"\x{2015}"}, scalar( keys %h ), "\n";',
    'sub w { my $p = \$_[0]; $$p .= "!"; return } my %h = ( f("\x{2014}") => 5 ); w( $h{ f("\x{2014}") } ); print $h{"\x{2014}"}, "\n";',
    'my %h = ( f("\x{2014}") => 5, b => 6 ); for my $v ( values %h ) { $v .= "!" } print $h{"\x{2014}"}, $h{b}, "\n";',
    'my %h = ( f("\x{2014}") => [ 1, 2 ] ); while ( my ( $k, $v ) = each %h ) { print enc("$k!"), scalar @$v, "\n" }',
) {
    my ( $fh, $pl ) = Chalk::Test::Temp->file('.pl');
    print $fh "use v5.42; sub f (\$x) { return \$x } sub enc (\$s) { utf8::encode(\$s); return \$s }\n$src\n"; close $fh;
    my $r = Chalk::CodeGen::Harness::TapDiff->compare($pl);
    is $r->{verdict}, 'SAME', $src or diag $r->{why} // explain $r;
}

done_testing;

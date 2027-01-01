# ABOUTME: `sort { $a->cmp($b) }` where cmp reads `$_[1]{v}` runs: a read makes a hash only of an undef element.
# ABOUTME: Where the list does hold one, perl makes that element a hash, and T2 stops with a message.
use 5.42.0;
use lib 'lib', 't/lib';
use Test::Chalk;
use Chalk::Test::Temp;

my $SON = $ENV{PERL5_SON_LIB} // "$ENV{HOME}/dev/perl5-son/lib";
plan skip_all => "perl5-son not found at $SON (set PERL5_SON_LIB)" unless -f "$SON/B/SoN.pm";
require Chalk::CodeGen::Harness::TapDiff;

sub run ($src) {
    my ( $fh, $path ) = Chalk::Test::Temp->file('.pl');
    print {$fh} "use v5.42;\n$src\n";
    close $fh or die $!;
    return Chalk::CodeGen::Harness::TapDiff->compare( $path, inc => [] );
}
my $class = 'package P { sub new { bless { v => $_[1] }, $_[0] } sub cmp { $_[0]{v} <=> $_[1]{v} } }' . "\n";
my %runs = (
    'a method'         => $class . 'my @o = map { P->new($_) } 3, 1, 2; say join ",", map { $_->{v} } sort { $a->cmp($b) } @o;',
    'a sub'            => 'sub by { $_[0]{v} <=> $_[1]{v} } my @o = map { { v => $_ } } 3, 1, 2; say join ",", map { $_->{v} } sort { by( $a, $b ) } @o;',
    'the other way'    => $class . 'my @o = map { P->new($_) } 3, 1, 2; say join ",", map { $_->{v} } sort { $b->cmp($a) } @o;',
    'undef, only read' => 'my @o = ( 2, undef, 1 ); say join ",", map { $_ // "none" } sort { ( $a // 9 ) <=> ( $b // 9 ) } @o;',
);
for my $name ( sort keys %runs ) {
    my $got = run( $runs{$name} );
    is( $got->{verdict}, 'SAME', $name ) or diag $got->{why};
}
my $undef = run('sub by { no warnings; ( $_[0]{v} // 0 ) <=> ( $_[1]{v} // 0 ) } my @o = ( { v => 3 }, undef ); my @s = sort { by( $a, $b ) } @o; say defined $s[0] ? "made" : "undef";');
is( $undef->{perl}{out}, "made\n", 'perl makes an undef element a hash' );
isnt( $undef->{llvm}{out} // '', "undef\n", 'T2 prints nothing perl does not' );
like( ( $undef->{llvm}{err} // '' ) . ( $undef->{why} // '' ), qr/a sort comparator made an undef element/, 'it says why it stops' );
done_testing;

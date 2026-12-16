# ABOUTME: WireReads->check keeps nothing of the graph it read once it returns: no closure that
# ABOUTME: calls itself holds the graph's nodes, so wire-verify.t over 23k wires does not grow.
use 5.42.0;
use lib 'lib', 't/lib';
use Chalk::Sereal::Decoder ();
use Test::Chalk;
use Scalar::Util qw(weaken);
use Chalk::IR::Serialize::WireReads;

my $SON = $ENV{PERL5_SON_LIB} // "$ENV{HOME}/dev/perl5-son/lib";
plan skip_all => "perl5-son not found at $SON (set PERL5_SON_LIB)" unless -f "$SON/B/SoN.pm";

# WHY (audit 8 gates). t/bootstrap/ir/wire-verify.t checks every lib and
# probe wire in one process and ran out of memory at 4 GB: check grew about
# 57 KB a wire. `my $f; $f = sub { ... $f->(...) ... }` holds itself, and with
# itself the consumer index it closed over.
my @wires;
for my $f ( ( sort glob 't/data/audit-probes/ttrb*.pl' )[ 0 .. 39 ] ) {
    my $json = qx($^X -I$SON -MO=-q,SoN,sereal $f 2>/dev/null);
    push @wires, $json if length $json;
}
cmp_ok( scalar @wires, '>=', 20, 'the probes compiled' );

my @kept;
for my $json (@wires) {
    my $w = Chalk::Sereal::Decoder->new->decode($json);
    my @nodes = map { ( $_->{nodes} // [] )->@* } values( ( $w->{methods} // {} )->%* );
    for my $g ( sort keys( ( $w->{methods} // {} )->%* ) ) {
        eval { Chalk::IR::Serialize::WireReads->new->check( $g, $w->{methods}{$g} ); 1 };
    }
    my @weak = @nodes;
    weaken $_ for @weak;
    undef $w;
    @nodes = ();
    push @kept, grep { defined } @weak;
}
is( scalar @kept, 0, 'every node the wires held is freed once check returns' );

done_testing;

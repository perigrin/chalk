# ABOUTME: AuditProbe::precompile compiles through the gates' shared wire cache (SON_WIRE_SHARE), under
# ABOUTME: PERL_HASH_SEED=0: a probe's wire is compiled once a gates run, whoever asks for it first.
use 5.42.0;
use lib 'lib', 't/lib';
use Test::Chalk;
use Chalk::Test::Temp;
use Chalk::CodeGen::Harness::AuditProbe ();

my $SON = $ENV{PERL5_SON_LIB} // "$ENV{HOME}/dev/perl5-son/lib";
my $xs  = $ENV{SON_XS} // "$SON/../blib/arch";
plan skip_all => "no B::SoN with a shared wire cache at $SON" unless eval { local @INC = ( $SON, @INC ); require SoN::WireBatch; SoN::WireBatch->can('share_key') };
plan skip_all => "no built XS at $xs" unless -e "$xs/auto/SoN/SoN.so";
local $ENV{SON_XS} = $xs;

# WHY. The probes gate, chalk's wire-verify.t and the producer's ratchet each
# compiled the same ~24k probes (B::SoN's docs/memory/
# one-wire-cache-keyed-on-every-input.md): one cache, keyed on every input,
# lets the second ask take the first one's wire.
my $dir = Chalk::Test::Temp->dir;
local $ENV{SON_WIRE_SHARE} = "$dir/share";
open my $o, '>', "$dir/a.pl" or die $!;
print $o qq{my %h = (a => 1, b => 2);\nprint join(",", sort keys %h), "\\n";\n};
close $o;
mkdir "$dir/w1";
mkdir "$dir/w2";
my $p1 = Chalk::CodeGen::Harness::AuditProbe::precompile( ["$dir/a.pl"], "$dir/w1", 1, 60 );
my $p2 = Chalk::CodeGen::Harness::AuditProbe::precompile( ["$dir/a.pl"], "$dir/w2", 1, 60 );
is( $p2->{"$dir/a.pl"}{status}, 0, 'the second precompile has the wire' );
sub slurp ($f) { open my $i, '<', $f or return ''; local $/; <$i> }
ok( length slurp( $p1->{"$dir/a.pl"}{out} ) && slurp( $p1->{"$dir/a.pl"}{out} ) eq slurp( $p2->{"$dir/a.pl"}{out} ), 'the same wire' );
my @hits = grep {/\S/} split /\n/, slurp("$dir/share/hits");
is( scalar @hits, 1, 'taken from the cache, not compiled again' );
# (a line is a Sereal record in hex, of B::SoN's own protocol: \x61, a string of one byte)
like( pack( 'H*', $hits[0] // '' ), qr/PERL_HASH_SEED\x{61}0/, 'compiled under PERL_HASH_SEED=0, as every gate compiles a wire' );
ok( -e $p2->{"$dir/a.pl"}{out} . '.err', 'with its stderr (run_probe names a refusal from it)' );

done_testing;

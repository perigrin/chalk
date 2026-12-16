# ABOUTME: A package container's metaclass is the one the wire names: the
# ABOUTME: loader maps the bare name to Chalk::Impl::<name>, and decides nothing.

use 5.42.0;
use lib 'lib', 't/lib';
use Chalk::Sereal::Decoder ();
use Test::Chalk;
use Chalk::Test::Temp;

my $PERL = "$ENV{HOME}/.local/share/pvm/versions/5.44.0/bin/perl";
my $SON  = $ENV{PERL5_SON_LIB} // "$ENV{HOME}/dev/perl5-son/lib";

plan skip_all => "perl5-son not found" unless -f "$SON/B/SoN.pm";
plan skip_all => "perl 5.44 not found" unless -x $PERL;

use Chalk::IR::Serialize::JSON ();

# B::SoN says which Impl class describes each container (perl5-son
# t/wire-a-container-names-its-metaclass.t). Which variables are special is a
# Perl fact, so chalk only follows the wire: rewriting the wire's name must
# change what chalk calls the container's metaobject.
sub entrydef_class ( $program, $sigil, $symbol, $rewrite = undef ) {
    my ( $fh, $tmp ) = Chalk::Test::Temp->file('.pl');
    print $fh $program;
    close $fh;
    my $json = qx($PERL -I$SON -MO=SoN,sereal,package=main $tmp 2>/dev/null);
    return 'no wire' unless $json =~ /\S/;
    my $wire = Chalk::Sereal::Decoder->new->decode($json);
    my $is   = sub ($n) { $n->{op} eq 'EntryDef' && $n->{fields}{sigil} eq $sigil && $n->{fields}{symbol} eq $symbol };
    if ( defined $rewrite ) {
        $_->{fields}{metaclass} = $rewrite for grep { $is->($_) } map { ( $_->{nodes} // [] )->@* } values $wire->{methods}->%*;
    }
    my $graphs = Chalk::IR::Serialize::JSON::from_json( $wire );
    my ($e) = grep { $_->operation eq 'EntryDef' && $_->sigil eq $sigil && $_->symbol eq $symbol } map { $_->nodes->@* } values %$graphs;
    return $e ? $e->metaobject_class // 'plain' : 'no EntryDef';
}

is entrydef_class( 'sub p { $$ } print p(), "\n";', '$', '$' ), 'Chalk::Impl::PROCESS_ID', '$$ is the wire\'s PROCESS_ID';
is entrydef_class( 'sub p { $main::g } print p(), "\n";', '$', 'g' ), 'plain', 'a Scalar is plain: a target loads and stores it';
is entrydef_class( 'sub p { $main::g } print p(), "\n";', '$', 'g', 'PROCESS_ID' ), 'Chalk::Impl::PROCESS_ID',
    'a wire that names PROCESS_ID is followed';
is entrydef_class( 'sub p { $$ } print p(), "\n";', '$', '$', 'Scalar' ), 'plain', 'chalk keeps no table of its own';

done_testing;

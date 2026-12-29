# ABOUTME: Chalk::IR::Analysis::Calls builds the MOP from the wire's classes and connects each call to what
# ABOUTME: it runs, on its own: it loads no type inference, and type inference reads the MOP, not the wire.
use 5.42.0;
use lib 'lib', 't/lib';
use Test::Chalk;
use Chalk::Test::Temp;
use Chalk::IR::Analysis::Calls;
use Chalk::IR::Loader ();
use Chalk::Sereal::Decoder;

my $PERL = "$ENV{HOME}/.local/share/pvm/versions/5.44.0/bin/perl";
my $SON  = $ENV{PERL5_SON_LIB} // "$ENV{HOME}/dev/perl5-son/lib";
plan skip_all => "perl5-son not found at $SON" unless -f "$SON/B/SoN.pm";
plan skip_all => "perl 5.44 not found"         unless -x $PERL;

ok( Chalk::IR::Analysis::Calls->isa('Chalk::IR::Analysis'), 'an analysis' );
unlike( do { local $/; open my $h, '<', $INC{'Chalk/IR/Analysis/Calls.pm'} or die; <$h> },
    qr/^use Chalk::IR::Analysis::Types/m, 'it needs no type inference' );
is_deeply( Chalk::IR::Analysis::Calls->run( {} ), {}, 'it runs on no graphs' );

my ( $fh, $tmp ) = Chalk::Test::Temp->file('.pl');
print $fh <<'SRC';
use v5.42; use feature 'class'; no warnings 'experimental::class';
class Counter { field $n :param = 1; field @seen; method inc { push @seen, $n; $n += 1; return $n } }
sub twice ($x) { return $x * 2 }
package Lazy { our $AUTOLOAD; sub AUTOLOAD { return "auto" } }
my $c = Counter->new( n => 4 );
print twice( $c->inc ), Lazy::missing(), "\n";
SRC
close $fh;
my $bytes = qx($PERL -I$SON -MO=-q,SoN,sereal $tmp 2>/dev/null);
die "B::SoN produced no wire\n" unless length $bytes;
my $wire = Chalk::Sereal::Decoder->new->decode($bytes);
my %graphs = map { $_ => Chalk::IR::Loader::_deserialize_graph( $wire->{methods}{$_} ) } sort keys $wire->{methods}->%*;
Chalk::IR::Analysis::Calls->run( \%graphs, $wire->{classes} );

my $mop = $graphs{'main::__PROGRAM__'}->mop;
ok( $mop && $mop->is_sealed, 'the program has its sealed MOP' );
my ( $n, $seen ) = $mop->for_class('Counter')->fields;
is( $seen->type, 'ArrayRef', 'an array field is a reference to the object\'s own array' );
my %runs = map { ( $_->name => $_->target ) } grep { $_->operation eq 'Call' && $_->can('target') && $_->target }
    Chalk::IR::Analysis::Calls::_all_graph_nodes( $graphs{'main::__PROGRAM__'} );
is( $runs{'main::twice'} && $runs{'main::twice'}->name, 'twice', 'a call of a sub runs that sub' );
is( $runs{inc} && $runs{inc}->class->name, 'Counter', 'a method call runs its class\'s method' );
is( $runs{'Lazy::missing'} && $runs{'Lazy::missing'}->name, 'AUTOLOAD', 'a call of a sub no one defines runs AUTOLOAD' );

require Chalk::IR::Analysis::Types;
is( join( ' ', grep { Chalk::IR::Analysis::Types->can($_) } qw(hydrate _replay_classes _attach_call_targets _attach_autoload
        _attach_formats _attach_glob_bound_subs _rewrite_tied_scalars _answer_sub_defined return_reading_for_want) ),
    '', 'type inference has none of it' );
Chalk::IR::Analysis::Types->run( \%graphs );
is( $n->type, 'Int', 'type inference types a field from the MOP alone' );

done_testing;

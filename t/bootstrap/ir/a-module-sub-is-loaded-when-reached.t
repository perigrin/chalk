# ABOUTME: a followed module's sub is loaded only when the program may run it:
# ABOUTME: called by name, or by a method call that may dispatch to it.
use 5.42.0;
use lib 'lib', 't/lib';
use Test::Chalk;
use Chalk::IR::Loader;

my $call = sub (%f) { { op => 'Call', fields => {%f} } };
my %methods = (
    'main::__PROGRAM__' => { nodes => [
        $call->( name => 'M::used', dispatch_kind => 'direct' ),
        $call->( name => 'import', class_name => 'Greet', dispatch_kind => 'method' ),
        $call->( name => 'speak', dispatch_kind => 'method' ),
    ] },
    'Greet::import' => { nodes => [] },
    'M::used'       => { nodes => [], module => 'M' },
    'M::unused'     => { nodes => [], module => 'M' },
    'M::import'     => { nodes => [], module => 'M' },
    'M::speak'      => { nodes => [], module => 'M' },
);
my %classes = ( Greet => { name => 'Greet' } );
my %r = map { $_ => 1 } Chalk::IR::Loader::_reachable_methods( \%methods, \%classes );

ok $r{'M::used'},    'a module sub called by name is reached';
ok !$r{'M::unused'}, 'one nothing calls is not';
ok !$r{'M::import'}, 'Greet->import reaches Greet::import, not every import';
ok $r{'M::speak'},   'a method call on an unknown invocant may reach any sub of its name';

# A METHOD CALL ON AN OBJECT ITS CLASS IS KNOWN OF (`$self->kind` in Base) runs
# the object's own class's: Base's, or one of any class below it that has its
# own. `Base->kind`, the class written out, runs Base's.
my $invocant = sub ($on) { ( { id => 1, $on->%* }, { op => 'Call', inputs => [1], fields => { name => 'kind', class_name => 'Base', dispatch_kind => 'method' } } ) };
my %below = ( Base => { name => 'Base' }, Mid => { name => 'Mid', parents => ['Base'] }, Leaf => { name => 'Leaf', parents => ['Mid'] }, Other => { name => 'Other' } );
my %kinds = map { ( "${_}::kind" => { nodes => [], module => $_ } ) } qw(Base Leaf Other);
%r = map { $_ => 1 } Chalk::IR::Loader::_reachable_methods( { %kinds, 'main::__PROGRAM__' => { nodes => [ $invocant->( { op => 'Parameter' } ) ] } }, \%below );
is join( ' ', sort grep { /kind/ } keys %r ), 'Base::kind Leaf::kind', 'a method call on an object reaches the overrides below its class';
%r = map { $_ => 1 } Chalk::IR::Loader::_reachable_methods( { %kinds, 'main::__PROGRAM__' => { nodes => [ $invocant->( { op => 'Constant', fields => { const_type => 'string', value => 'Base' } } ) ] } }, \%below );
is join( ' ', sort grep { /kind/ } keys %r ), 'Base::kind', '... and one on a class written out, only that class\'s';

# WITH TWO PARENTS, each that has the sub is loaded: which one runs is the order of the object's class.
my %two = ( %below, Both => { name => 'Both', parents => [ 'Mid', 'Other' ] } );
%r = map { $_ => 1 } Chalk::IR::Loader::_reachable_methods( { %kinds, 'main::__PROGRAM__' => { nodes => [ { id => 1, op => 'Constant', fields => { const_type => 'string', value => 'Both' } }, { op => 'Call', inputs => [1], fields => { name => 'kind', class_name => 'Both', dispatch_kind => 'method' } } ] } }, \%two );
is join( ' ', sort grep { /kind/ } keys %r ), 'Base::kind Other::kind', 'a method call on a class of two parents reaches the sub of each';

# A MODULE SUB B::SoN REFUSED (wire `refused`) is absent; reaching it refuses
# the program in the module's own words, not as a call to an unknown sub.
my %refused = ( 'M::g' => 'GAP: `goto` transfers control and is not compiled' );
my %prog = ( 'main::__PROGRAM__' => { nodes => [ $call->( name => 'M::g', dispatch_kind => 'direct' ) ] } );
ok !eval { Chalk::IR::Loader::_reachable_methods( \%prog, {}, \%refused ); 1 },
    'a direct call to a refused module sub refuses';
like $@, qr/M::g.*`goto` transfers control/, '... in the module\'s words';
%prog = ( 'main::__PROGRAM__' => { nodes => [ $call->( name => 'g', class_name => 'M', dispatch_kind => 'method' ) ] } );
ok !eval { Chalk::IR::Loader::_reachable_methods( \%prog, {}, \%refused ); 1 },
    'so does M->g, which dispatches to it';
# ONLY WHERE IT SURELY RUNS: a method call on an unknown invocant may reach a
# sub of its name, and a module sub reached that way may call the refused one;
# neither is reason to refuse the program.
%prog = ( 'main::__PROGRAM__' => { nodes => [ $call->( name => 'import', dispatch_kind => 'method' ) ] },
          'M::import' => { nodes => [ $call->( name => 'M::g', dispatch_kind => 'direct' ) ], module => 'M' } );
ok eval { Chalk::IR::Loader::_reachable_methods( \%prog, {}, \%refused ); 1 },
    'a refused sub reached only through a guess refuses nothing' or diag $@;
%prog = ( 'main::__PROGRAM__' => { nodes => [ $call->( name => 'M::other', dispatch_kind => 'direct' ) ] }, 'M::other' => { nodes => [], module => 'M' } );
ok eval { Chalk::IR::Loader::_reachable_methods( \%prog, {}, \%refused ); 1 },
    'a refused sub nothing reaches refuses nothing' or diag $@;

# A REFERENCE TO A NAMED SUB (`\&M::f`, a Constant of const_type code) may be
# called through: the sub is reached, as a call by name reaches it (chalk's t/
# fixpoint-folds-the-old-value.t: `\&...::TypeLibrary::join_types`).
my $code = sub ($n) { { op => 'Constant', fields => { const_type => 'code', value => $n } } };
%prog = ( 'main::__PROGRAM__' => { nodes => [ $code->('M::reffed') ] },
          'M::reffed' => { nodes => [], module => 'M' }, 'M::not' => { nodes => [], module => 'M' } );
%r = map { $_ => 1 } Chalk::IR::Loader::_reachable_methods( \%prog, {} );
ok $r{'M::reffed'}, 'a module sub a code reference names is reached';
ok !$r{'M::not'},   '... and only that one';
%prog = ( 'main::__PROGRAM__' => { nodes => [ $code->('M::g') ] } );
ok !eval { Chalk::IR::Loader::_reachable_methods( \%prog, {}, \%refused ); 1 },
    'a code reference to a refused module sub refuses';
like $@, qr/M::g.*`goto` transfers control/, '... in the module\'s words';

done_testing;

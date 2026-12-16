# ABOUTME: a module sub's method call on its own invocant ($class->_x) may run a refused
# ABOUTME: sub of its own package: refused by name, not compiled to "Can't locate" at run time.
use v5.42.0;
use Test::More;
use Chalk::IR::Serialize::JSON;

sub call ( $name, %f ) { return { op => 'Call', id => 1, inputs => [], fields => { name => $name, %f } } }

# Chalk::Test::Temp: `dir` (reached) calls `$class->_free`, and B::SoN refused
# _free (its `while (1)`). Perl runs it; chalk emitted a method call that died
# "Can't locate object method".
my %methods = (
    'main::__PROGRAM__' => { nodes => [ call( 'dir', dispatch_kind => 'method', class_name => 'M' ) ] },
    'M::dir'            => { module => 'M', nodes => [ call( '_free', dispatch_kind => 'method' ) ] },
);
my $r = eval { Chalk::IR::Serialize::JSON::_reachable_methods( \%methods, { M => {} }, { 'M::_free' => 'GAP: loop' } ); 1 };
ok !$r, 'refused';
like $@, qr/may run M::_free, which is refused in its module: GAP: loop/, 'by name';

# Another module's refused sub of that name is no reason (it may never run).
%methods = (
    'main::__PROGRAM__' => { nodes => [ call( 'dir', dispatch_kind => 'method', class_name => 'M' ) ] },
    'M::dir'            => { module => 'M', nodes => [ call( '_free', dispatch_kind => 'method' ) ] },
    'N::g'              => { module => 'N', nodes => [] },
);
ok eval { Chalk::IR::Serialize::JSON::_reachable_methods( \%methods, { M => {}, N => {} }, { 'N::_free' => 'GAP: loop' } ); 1 },
    'a refused sub of another module is not reached' or diag $@;

done_testing;

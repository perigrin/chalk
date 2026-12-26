# ABOUTME: I3 gate-hardening: %StrPair type must be declared whenever it is referenced.
# ABOUTME: Verifies post-class re-emit guard for %StrPair mirrors the H1 memcmp guard.
use 5.42.0;
use utf8;

use lib 'lib', 't/lib';
use Test::Chalk;
use Chalk::CodeGen::Harness::Rooted qw(rooted);

use Chalk::IR::Graph;
use Chalk::IR::NodeFactory;
use Chalk::MOP;
use Chalk::Target::LLVM;

# I3 (R1 reopened):
# %StrPair is emitted by _emit_class_registry_ir when some method RETURNS Str
# (the $need_strpair LOCAL check at ~line 366 scans return_repr). But _need_strpair
# is also SET at ~3545 (New.:param Str binding in _lower_new) and this sets
# $ctx->{_need_strpair}=1 during lower_value — which happens BEFORE _emit_class_registry_ir
# runs. However, _emit_class_registry_ir uses a LOCAL variable scan, not $ctx->{_need_strpair}.
# So a class with a Str :param field but NO Str-returning methods: _lower_new emits
# %StrPair refs at line 3521-3545, but the LOCAL scan at 365-372 finds no Str return ->
# %StrPair NOT declared -> lli rejects ("base element of getelementptr must be sized").
#
# Same pattern as H1 memcmp: the flag is propagated/set but the post-class re-emit
# guard doesn't exist for _need_strpair.
#
# Fix: add post-class re-emit guarded by _strpair_emitted (mirror of _memcmp_emitted);
# set _strpair_emitted=1 at the existing line-376 emit site to prevent double-declare.

use Chalk::CodeGen::Harness::LLI;
my $LLI = Chalk::CodeGen::Harness::LLI->lli;

# Helper: build a class with a Str :param field but NO Str-returning methods.
# The outer graph calls the Int-returning method -> class scan returns $need_strpair=0
# -> %StrPair NOT emitted. But _lower_new emits %StrPair* references during param binding.
sub build_str_param_int_return_graph {
    my $f   = Chalk::IR::NodeFactory->new;
    my $mop = Chalk::MOP->new;
    my $cls = $mop->declare_class('StrParamIntReturn');

    $cls->declare_field('name', sigil => '$', type => 'Str',
        attributes => [':param']);

    # Method returns Int (not Str) — line 372 scan gets $need_strpair=0
    my $int_body = $f->make('Constant', value => 42, const_type => 'integer');
    $int_body->set_stamp( Chalk::MOP::Type->named('Int') );
    my $m = $cls->declare_method('get_int', graph => Chalk::IR::Graph->new, return_type => 'Int');
    $m->graph->merge($f->make_cfg('Return', inputs => [$int_body]));

    $mop->seal;

    my $str_val = $f->make('Constant', value => 'hello', const_type => 'string');
    $str_val->set_stamp( Chalk::MOP::Type->named('Str') );

    # New with Str :param — _lower_new at line ~3521 emits %StrPair instructions
    my $new_obj = $f->make('Call', dispatch_kind => 'method', name => 'new',
        class_name  => 'StrParamIntReturn',
        param_names => ['name'],
        inputs      => [$str_val],
    );
    $new_obj->set_stamp( Chalk::MOP::Type->named('Object') );

    # Call the Int method (so the outer Return is Int, not Str)
    my $call = $f->make('Call',
        dispatch_kind => 'method',
        name          => 'get_int',
        class_name    => 'StrParamIntReturn',
        inputs        => [$new_obj],
    );
    $call->set_stamp( Chalk::MOP::Type->named('Int') );

    my $ret = $f->make_cfg('Return', inputs => [$call]);
    return ($ret, $f, $mop);
}

# Test 1: Str :param field + Int-returning method -> .ll must have %StrPair declaration
# Before I3 fix: _lower_new emits %StrPair* refs but %StrPair not declared -> lli rejects.
# After I3 fix: post-class re-emit block adds %StrPair when _need_strpair set.
subtest 'Str :param field + Int-returning method: %StrPair must be declared (I3)' => sub {
    my ($ret, $f, $mop) = build_str_param_int_return_graph();

    my ($ll, $err);
    eval { $ll = Chalk::Target::LLVM->lower(rooted($ret, $mop), mop => $mop) };
    $err = $@;

    ok(!defined $err || !length $err,
        'Str-param Int-return class: lower() does not die')
        or do { diag("error: $err"); done_testing(); return };

    # THE TYPE IS %Str NOW, and the property is unchanged: the boxed-Str type
    # must be declared EXACTLY ONCE. Once, not "at least once" -- a second
    # `%Str = type {...}` line is a redefinition and lli refuses the module,
    # which is the failure the collapse could most easily have introduced
    # (%StrPair and %Str each had their own render-once guard, and forwarding
    # one to the other is what keeps them from both firing).
    #
    # This file is named for %StrPair because that is the type whose CONDITIONAL
    # declaration made "declared after first use" a recurring bug (I3). %Str is
    # declared unconditionally at the prologue, so the ordering hazard is gone
    # -- but the once-ness is still worth pinning, and this is where it is
    # measured against a real emitted module.
    my @str_decls = ($ll =~ /^%Str\s*=/mg);
    is(scalar(@str_decls), 1,
        '.ll has exactly one %Str declaration (was %StrPair before the collapse)')
        or diag("Found " . scalar(@str_decls) . " %Str declarations (expected 1);\n"
                . "First 800 chars:\n" . substr($ll, 0, 800));

    # lli must accept the .ll
    require Chalk::Test::Temp;
    my ($fh, $tmpf) = Chalk::Test::Temp->file('.ll');
    binmode $fh, ':utf8';
    print $fh $ll;
    close $fh;
    my $out = qx($LLI $tmpf 2>&1);
    my $lli_exit = $? >> 8;
    is($lli_exit, 0, 'lli accepts .ll (no undeclared %StrPair)')
        or diag("lli output: $out\nFirst 800 chars of .ll:\n" . substr($ll, 0, 800));
};

# Test 2: a Str-returning method (line-376 path) still has exactly one %StrPair
# (no double-declare from both line-376 emit AND post-class re-emit).
subtest 'Str-returning method: exactly one %StrPair (I3 no double-declare)' => sub {
    my $f   = Chalk::IR::NodeFactory->new;
    my $mop = Chalk::MOP->new;
    my $cls = $mop->declare_class('StrReturn');

    my $str_val = $f->make('Constant', value => 'world', const_type => 'string');
    $str_val->set_stamp( Chalk::MOP::Type->named('Str') );

    my $m = $cls->declare_method('get_str', graph => Chalk::IR::Graph->new, return_type => 'Str');
    $m->graph->merge($f->make_cfg('Return', inputs => [$str_val]));

    $mop->seal;

    my $new_obj = $f->make('Call', dispatch_kind => 'method', name => 'new',
        class_name => 'StrReturn', param_names => [], inputs => []);
    $new_obj->set_stamp( Chalk::MOP::Type->named('Object') );

    my $call = $f->make('Call',
        dispatch_kind => 'method',
        name          => 'get_str',
        class_name    => 'StrReturn',
        inputs        => [$new_obj],
    );
    $call->set_stamp( Chalk::MOP::Type->named('Str') );

    my $ret = $f->make_cfg('Return', inputs => [$call]);

    my ($ll, $err);
    eval { $ll = Chalk::Target::LLVM->lower(rooted($ret, $mop), mop => $mop) };
    $err = $@;

    ok(!defined $err || !length $err,
        'Str-returning method: lower() does not die')
        or do { diag("error: $err"); done_testing(); return };

    # ONCE, not "at least once". The collapse gave %StrPair and %Str the same
    # name, and each had its own render-once guard -- so a double-declare is
    # the failure this step could most easily have introduced. lli refuses a
    # redefinition outright, which is why the count matters and not merely the
    # presence.
    my @str_decls = ($ll =~ /^%Str\s*=/mg);
    is(scalar(@str_decls), 1,
        'exactly one %Str declaration (no double-declare from post-class re-emit, I3)')
        or diag("Found " . scalar(@str_decls) . " declarations;\nFirst 600 chars:\n" . substr($ll, 0, 600));

    require Chalk::Test::Temp;
    my ($fh, $tmpf) = Chalk::Test::Temp->file('.ll');
    binmode $fh, ':utf8';
    print $fh $ll;
    close $fh;
    my $out = qx($LLI $tmpf 2>&1);
    my $lli_exit = $? >> 8;
    is($lli_exit, 0, 'lli accepts .ll (Str-returning method)')
        or diag("lli: $out\nFirst 600 chars:\n" . substr($ll, 0, 600));
};

done_testing();

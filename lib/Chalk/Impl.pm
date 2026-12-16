# ABOUTME: The implementation layer: Perl classes in lib/Chalk/Impl that chalk compiles into a
# ABOUTME: program as a special container's metaobject (%SIG's, %INC's) -- their wire, cached, and linked in.
use 5.42.0;
use utf8;

package Chalk::Impl;

use Digest::SHA qw(sha256_hex);
use File::Basename qw(dirname);
use File::Spec;
use File::Path qw(make_path);
use JSON::PP ();
use Chalk::IR::Node::EntryDef;
use Chalk::Sereal::Decoder ();

# docs/plans/2026-11-15-perls-special-hashes-have-mop-metaobjects.md, step 1:
# an Impl class is compiled by the same path as a program -- B::SoN's wire,
# chalk's loader, T2 -- and held to the same gates. Chalk, not the program's
# wire, owns it: B::SoN runs over its file once, and its wire is kept until the
# file changes. A program that uses the container it backs gets it linked in;
# one that does not gets nothing.

my $SON = $ENV{PERL5_SON_LIB} // "$ENV{HOME}/dev/perl5-son/lib";
my $DIR = File::Spec->catdir( dirname(__FILE__), 'Impl' );
my $LIB = File::Spec->catdir( dirname(__FILE__), File::Spec->updir );   # chalk's lib: an Impl class's own uses

# WHAT THE RUNTIME CALLS on a special container's metaobject: its constructor
# (a feature class's field defaults and ADJUST blocks), the container
# protocol, and a class's own start-up and registry entry points. Linked in:
# these and what they reach -- never the rest of a class's code.
my @PROTOCOL = qw(new FETCH STORE EXISTS DELETE CLEAR FIRSTKEY NEXTKEY);
my %ROOTS = ( 'Chalk::Impl::INC' => ['enter'], 'Chalk::MOP::Class' => ['declare_symbols'] );
my %WIRE;   # class -> its decoded wire, this process

# THE MODULES BUILT INTO CHALK (perigrin: strict and warnings are built into
# the system): a use or a require of one always succeeds, loads no file, and
# enters it in the module registry (%INC's metaobject).
my %BUILT_IN = map { ( $_ => 1 ) } qw(strict.pm warnings.pm);

# THE MODULES WHOSE FILES LOAD NO OTHER (perl's pragmas strict, warnings,
# utf8, feature): a program that loads only these has an %INC chalk knows
# whole -- perl starts with it empty.
my %LOADS_NO_OTHER = map { ( $_ => 1 ) } qw(strict.pm warnings.pm utf8.pm feature.pm);

# loads_no_other($name) -> true for a module whose file loads no other.
sub loads_no_other ($name) { return $LOADS_NO_OTHER{ inc_key($name) } ? 1 : 0 }

# inc_key($name) -> %INC's key for a module named either way (Foo::Bar or
# Foo/Bar.pm); a file by its path (t/test.pl) as it is.
sub inc_key ($name) { return $name =~ m{[./]} ? $name : join( '/', split /::/, $name ) . '.pm' }

# is_built_in($name) -> true for a module built into chalk.
sub is_built_in ($name) { return $BUILT_IN{ inc_key($name) } ? 1 : 0 }

# perl_may_warn($nodes) -> why perl may raise warnings of its own in the
# program loaded last (whose nodes, all of them, are given), or undef: a
# `use warnings`, a `use VERSION` of 5.35 or later, $^W, a module B::SoN
# followed (its own code may turn them on). Chalk raises none of perl's own
# warnings, so a __WARN__ handler there would miss calls perl makes.
#
# perl's warning switches are B::SoN's `dowarn`: -X turns every warning off
# (`use warnings` too), -W every one on (`no warnings` too), -w (or a
# compile-time $^W) those no `use warnings` decides. A wire that does not say
# them is refused by name.
#
# Where warnings may be on but every handler the program can store in
# $SIG{__WARN__} does nothing, stored before anything else runs
# (warn_handlers_do_nothing), whether perl calls one changes nothing: undef.
# $root is the main program's Return.
sub perl_may_warn ($root, @nodes) {
    my $why = warnings_may_be_on(@nodes) // return undef;
    return undef if $Chalk::IR::Serialize::JSON::DOWARN && warn_handlers_do_nothing($root, @nodes);
    return $why;
}

# warnings_may_be_on(@nodes) -> why perl's own warnings may be on somewhere in
# the program (see perl_may_warn), or undef: whether or not a handler takes them.
sub warnings_may_be_on (@nodes) {
    my $sw = $Chalk::IR::Serialize::JSON::DOWARN
        // return "the wire does not say perl's warning switches (-w, -W, -X)";
    return undef if $sw->{all_off};
    return $sw->{all_on} ? '-W'
        : $Chalk::IR::Serialize::JSON::USED_MODULES{warnings} ? 'use warnings'
        : ( grep { $_ >= 5.035 } keys %Chalk::IR::Serialize::JSON::USED_VERSIONS ) ? 'a use VERSION of 5.35 or later'
        : %Chalk::IR::Serialize::JSON::FOLLOWED ? 'a module compiled in'
        : $sw->{on} ? '-w or $^W'
        : ( grep { $_->operation eq 'EntryDef' && ( $_->symbol // '' ) eq "\cW" } @nodes ) ? '$^W'
        : undef;
}

# warn_handlers_do_nothing($root, @nodes) -> true where every handler the
# program (main's Return, and all of its nodes) can put in $SIG{__WARN__} is a
# sub whose body does nothing (`sub { }`): each use of %SIG is an element of a
# constant key, and each store into `__WARN__` -- a `local` puts back what was
# there -- is of such a sub, AND IS THE FIRST THING THE PROGRAM DOES (main's
# control chain starts with it; no BEGIN or END block runs code): perl's own
# warning before the store goes to STDERR, where chalk writes none. Anything
# else (a store after another effect or in a sub, another key's name made at
# run time, %SIG read or referred to whole, a handler with a body, a module
# compiled in that may set one where the wire does not show) is no proof:
# false.
sub warn_handlers_do_nothing ($root, @nodes) {
    return 0 if %Chalk::IR::Serialize::JSON::FOLLOWED;
    return 0 if @Chalk::IR::Serialize::JSON::PHASE_GRAPHS;
    require Chalk::IR::Graph;
    my @start = grep { $_->operation eq 'Start' } Chalk::IR::Graph::own_nodes($root);
    return 0 unless @start == 1;
    my $start = $start[0];
    my %empty_op = map { ( $_ => 1 ) } qw(Start Return Constant MemStart);
    my $does_nothing = sub ($v) {
        return 0 unless blessed($v) && $v->operation eq 'AnonSub' && !grep { blessed($_) } $v->inputs->@*;
        my $sub = $v->sub;
        return 0 unless blessed($sub) && $sub->can('graph') && $sub->graph;
        # an ArrayLiteral of nothing is the bare-return face `sub { }` returns
        return !grep {
            !$empty_op{ $_->operation }
                && !( $_->operation eq 'ArrayLiteral' && !grep { blessed($_) } $_->inputs->@* )
        } $sub->graph->component;
    };
    for my $sig (grep { $_->operation eq 'EntryDef' && ( $_->metaobject_class // '' ) eq 'Chalk::Impl::SIG' } @nodes) {
        for my $el (grep { blessed($_) } ( $sig->consumers // [] )->@*) {
            my ($h, $k) = $el->inputs->@*;
            return 0 unless $el->operation eq 'Subscript' && refaddr($h) == refaddr($sig)
                && blessed($k) && $k->operation eq 'Constant' && defined $k->value;
            next unless $k->value eq '__WARN__';
            for my $u (grep { blessed($_) } ( $el->consumers // [] )->@*) {
                my ($t, $v) = $u->inputs->@*;
                next if $u->operation eq 'Assign' && refaddr($t) == refaddr($el) && $does_nothing->($v)
                    && blessed( $u->control_in ) && refaddr( $u->control_in ) == refaddr($start);
                return 0;
            }
        }
    }
    return 1;
}

# file_of($class) -> the file an Impl class is written in.
sub file_of ($class) {
    die "Chalk::Impl: no class of chalk's own: $class\n" unless $class =~ /\AChalk::\w+(?:::\w+)*\z/;
    return File::Spec->catfile( $LIB, split( /::/, $class ) ) . '.pm';
}

# wire($class) -> the class's wire (decoded), B::SoN's translation of its
# file: wire v2, as the program's (a v1 graph linked into a v2 wire was read
# with its memory as an input; B::SoN writes v2 only since stage 6). Made once
# per content of the file, kept in a cache directory.
sub wire ($class) {
    return $WIRE{$class} if $WIRE{$class};
    my $file = file_of($class);
    open my $fh, '<:raw', $file or die "GAP: $class, the metaobject of a container the program uses, has no file ($file)\n";
    my $src = do { local $/; readline($fh) };
    close $fh;
    my $son = File::Spec->catfile( $SON, 'B', 'SoN.pm' );
    die "GAP: $class cannot be compiled in: B::SoN is not at $SON (set PERL5_SON_LIB)\n" unless -f $son;
    # (its wire is its file's and what that uses: the MOP and the Impl layer,
    # which depend on nothing above them -- t/bootstrap/mop-depends-on-nothing.t)
    my @deps = sort( glob( File::Spec->catfile( $LIB, 'Chalk', 'MOP', '*.pm' ) ), glob( File::Spec->catfile( $LIB, 'Chalk', 'MOP', '*', '*.pm' ) ),
        glob( File::Spec->catfile( $LIB, 'Chalk', 'MOP.pm' ) ), glob( File::Spec->catfile( $DIR, '*.pm' ) ) );
    my $key = sha256_hex( "wire v2 sereal", $src, ( stat $son )[9] // 0, map { ( $_, ( stat $_ )[9] // 0, -s $_ ) } @deps );
    my $cache = File::Spec->catdir( File::Spec->tmpdir, "chalk-impl-$<" );
    my $path  = File::Spec->catfile( $cache, "$class-$key.srl" =~ s/::/-/gr );
    my $bytes;
    if ( open my $in, '<:raw', $path ) { local $/; $bytes = readline($in); close $in }
    unless ( defined $bytes && length $bytes ) {
        $bytes = qx($^X -I$SON -I$LIB -MO=-q,SoN,sereal,package=$class $file 2>/dev/null);
        die "GAP: $class cannot be compiled in: B::SoN gave no wire for $file\n" unless $? == 0 && length $bytes;
        make_path($cache);
        my $tmp = "$path.$$";
        if ( open my $out, '>:raw', $tmp ) { print $out $bytes; close $out; rename $tmp, $path }
    }
    return $WIRE{$class} = Chalk::Sereal::Decoder->new->decode($bytes);
}

# needed($data) -> the Impl classes a program's wire needs: those whose
# container one of the graphs it may run names.
sub needed ($data) {
    my %need;
    # (a followed module's sub the program never reaches is no use of one)
    require Chalk::IR::Serialize::JSON;
    my $m = $data->{methods} // {};
    my @run = Chalk::IR::Serialize::JSON::_reachable_methods( $m, $data->{classes} // {}, $data->{refused} // {} );
    my @graphs = ( ( map { $m->{$_} } @run ), ( $data->{phase_blocks} // [] )->@* );
    for my $g (@graphs) {
        my $ns = $g->{nodes} // [];
        for my $n ( ref $ns eq 'HASH' ? values %$ns : @$ns ) {
            # (B::SoN's read of $ENV{KEY}: %ENV's metaobject's FETCH)
            $need{'Chalk::Impl::ENV'} = 1 if ( $n->{op} // '' ) eq 'EnvRead';
            next unless ( $n->{op} // '' ) eq 'EntryDef';
            my $f = $n->{fields} // {};
            # (the wire names the metaclass; the node says what class that is)
            my $c = Chalk::IR::Node::EntryDef->new( id => 'wire', package => $f->{package} // '', sigil => $f->{sigil},
                symbol => $f->{symbol} // '', metaclass => $f->{metaclass} )->metaobject_class or next;
            $need{$c} = 1;
        }
    }
    return sort keys %need;
}

# link_json($json) -> the program's JSON wire with the Impl classes it needs
# linked in (see link), or $json itself where it needs none.
sub link_json ($json) {
    # (a cheap look first: a wire naming no special container is not decoded twice)
    # (perl's special containers by name, and any stash: a name ending in ::)
    return $json unless $json =~ /"symbol"\s*:\s*"(?:SIG|INC|ENV|\$|<|!|\/|\w+(?:::\w+)*::)"|"op"\s*:\s*"EnvRead"/;
    my $data = JSON::PP->new->utf8->decode($json);   # (the wire is UTF-8: kept so)
    my @need = needed($data) or return $json;   # (list context: needed is a sort)
    return JSON::PP->new->utf8->canonical->encode( link_wire($data) );
}

# link_wire($data) -> the program's decoded wire, with the Impl classes it needs
# linked in: their subs and their class records. Changed in place.
sub link_wire ($data) {
    for my $class ( needed($data) ) {
        my $w = wire($class);
        # ITS OWN BEGIN BLOCKS may only be `use`s (a pragma, a version): an
        # Impl class runs nothing at compile time.
        for my $p ( ( $w->{phase_blocks} // [] )->@* ) {
            my @eff = grep {
                my $op = $_->{op} // '';
                $op !~ /\A(?:Start|Constant|MemStart|Return)\z/
                    && !( $op eq 'Call' && ( ( $_->{fields} // {} )->{name} // '' ) =~ /\A(?:require|import|unimport|VERSION)\z/ )
            } ( $p->{nodes} // [] )->@*;
            die "GAP: $class has a $p->{phase} block of its own (an Impl class runs nothing at compile time)\n" if @eff;
        }
        die "GAP: the program defines $class, which is chalk's own (the metaobject of a container it uses)\n"
            if ( $data->{classes} // {} )->{$class} || grep { /\A\Q$class\E::/ } keys +( $data->{methods} // {} )->%*;
        link_class( $data, $class, $w );
    }
    return $data;
}

# link_class($data, $class, $wire): the subs of $class's wire the runtime's
# roots reach (the protocol, its constructor's defaults, its own entry
# points), and the class records they belong to, into the program's wire --
# as the program's own code, so the loader keeps them and counts none of
# their files among the modules the program followed. A sub of a record not
# reached is named in its stash, unloaded (as the loader does for a module's).
sub link_class ($data, $class, $w) {
    require Chalk::IR::Serialize::JSON;
    my %m = ( $w->{methods} // {} )->%*;
    my %root = map { ( $_ => 1 ) } @PROTOCOL, ( $ROOTS{$class} // [] )->@*;
    my $is_root = sub ($k) {
        my ($pkg, $sub) = $k =~ /\A(.+)::(\w+)\z/ or return 0;
        return $pkg eq $class && ( $root{$sub} || $sub =~ /\A__(?:DEFAULT|ADJUST)_\d+\z/ );
    };
    my %scope = map { ( $_ => { $m{$_}->%*, ( $is_root->($_) ? () : ( module => $class ) ) } ) } keys %m;
    delete $scope{$_}{module} for grep { $is_root->($_) } keys %scope;
    my %run = map { ( $_ => 1 ) } Chalk::IR::Serialize::JSON::_reachable_methods( \%scope, $w->{classes} // {}, $w->{refused} // {} );
    for my $k (sort keys %run) {
        die "GAP: the program defines $k, which is chalk's own ($class, a container's metaobject)\n" if $data->{methods}{$k};
        my %g = $m{$k}->%*;
        delete $g{module};
        $g{impl} = $class;   # (chalk's own code: the loader's whole-program questions are not about it)
        $data->{methods}{$k} = \%g;
    }
    for my $cname ( sort keys +( $w->{classes} // {} )->%* ) {
        my $cd = $w->{classes}{$cname};
        my $linked = $cname eq $class || grep { /\A\Q$cname\E::\w+\z/ } keys %run;
        next unless $linked;
        die "GAP: the program defines $cname, which is chalk's own ($class, a container's metaobject)\n" if ( $data->{classes} // {} )->{$cname};
        my %rec = %$cd;
        delete $rec{external};
        for my $kind (qw(subs methods)) {
            my $h = $rec{$kind} or next;
            my %keep;
            for my $n ( keys %$h ) {
                my $gk = ref $h->{$n} eq 'HASH' ? $h->{$n}{graph} // '' : $h->{$n} // '';
                if ( $run{$gk} ) { $keep{$n} = $h->{$n} } else { push $rec{unloaded}->@*, $n }
            }
            $rec{$kind} = \%keep;
        }
        $data->{classes}{$cname} = \%rec;
    }
    die "GAP: B::SoN gave no class record for $class\n" unless $data->{classes}{$class};
    return;
}

1;

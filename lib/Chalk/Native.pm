# ABOUTME: Chalk's FFI: the C functor (perigrin's Functor::FFI proposal) held as data until chalk
# ABOUTME: parses `functor`; chalk's own Perl calls Chalk::Native::NAME(), T2 lowers it to the C call.
use 5.42.0;
use utf8;
use experimental 'class';
no warnings 'experimental::class';

# A metaobject written in Perl needs what perl's magic gets from C: getpid
# for $$, errno for $!. Writing `$$` in Chalk::Impl::PROCESS_ID would ask it
# again; a Native call asks the system.
# (docs/plans/2026-12-16-variables-through-the-mop.md)
#
# THE FUNCTOR, as the proposal writes it:
#
#   functor C :attach(libc) {
#       type Int is Int32;
#       sub getpid() Int32;
#       sub getuid() UInt32;
#       sub setreuid(Int32, Int32) Int32;
#   }
#
# shortcut: data, not syntax -- perl does not parse `functor`; becomes the
# declaration above when chalk's grammar has it. A C function here must be
# one the runtime declares (Runtime.pm), with that type: lli resolves it from
# the process (libc). An argument is an Int32: a %Slot's integer, truncated.
class Chalk::Native {
    my %FUNCTOR = (
        name   => 'C',
        attach => ['libc'],
        types  => { Int => 'Int32' },
        subs   => {
            getpid   => { args => [],                   returns => 'Int32' },
            getuid   => { args => [],                   returns => 'UInt32' },
            setreuid => { args => [ 'Int32', 'Int32' ], returns => 'Int32' },
        },
    );

    # How each C type is read into a %Slot: the LLVM type, and its extension to i64.
    my %C_TYPE = ( Int32 => { ll => 'i32', ext => 'sext' }, UInt32 => { ll => 'i32', ext => 'zext' } );

    # signature($name) -> the C signature of Chalk::Native::$name (c: the C
    # function; ll and ext: how its result is read; args: each argument's LLVM
    # type), or undef for a name that is no Native function.
    sub signature ($name) {
        my ($fn) = ( $name // '' ) =~ /\AChalk::Native::(\w+)\z/ or return undef;
        my $sub = $FUNCTOR{subs}{$fn} or return undef;
        return { c => $fn, $C_TYPE{ $sub->{returns} }->%*, args => [ map { $C_TYPE{$_}{ll} } $sub->{args}->@* ] };
    }

    # names -> every Native function's name.
    sub names () { return sort keys $FUNCTOR{subs}->%* }
}

1;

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
#   functor C :attach(libc) :attach(chalk-runtime) {
#       type Int is Int32;
#       sub getpid() Int32;
#       sub getuid() UInt32;
#       sub setreuid(Int32, Int32) Int32;
#       sub errno_message() Slot is t2_errno_str;
#       sub set_errno(Int32) Void is t2_set_errno;
#       sub getenv(CStr) CStr;
#       sub input_record_separator() Slot is t2_rs_get;
#       sub set_input_record_separator(Slot) Void is t2_rs_set;
#   }
#
# (chalk-runtime: errno is a C macro, no function; the runtime's own t2_*
# functions read and set it. Slot is the runtime's value, as it is.)
#
# shortcut: data, not syntax -- perl does not parse `functor`; becomes the
# declaration above when chalk's grammar has it. A C function here must be
# one the runtime declares or defines (Runtime.pm), with that type: lli
# resolves a declared one from the process (libc). An Int32 argument is a %Slot's integer, truncated; a Slot one is the %Slot;
# a CStr one the %Slot's string, NUL-terminated (a CStr result: NULL undef, else a string).
class Chalk::Native {
    my %FUNCTOR = (
        name   => 'C',
        attach => [ 'libc', 'chalk-runtime' ],
        types  => { Int => 'Int32' },
        subs   => {
            getpid   => { args => [],                   returns => 'Int32' },
            getuid   => { args => [],                   returns => 'UInt32' },
            setreuid => { args => [ 'Int32', 'Int32' ], returns => 'Int32' },
            errno_message => { args => [], returns => 'Slot', c => 't2_errno_str' },
            set_errno     => { args => ['Int32'], returns => 'Void', c => 't2_set_errno' },
            getenv                     => { args => ['CStr'], returns => 'CStr' },
            input_record_separator     => { args => [], returns => 'Slot', c => 't2_rs_get' },
            set_input_record_separator => { args => ['Slot'], returns => 'Void', c => 't2_rs_set' },
        },
    );

    # How each C type is read into a %Slot: the LLVM type, and its extension to i64.
    my %C_TYPE = ( Int32 => { ll => 'i32', ext => 'sext' }, UInt32 => { ll => 'i32', ext => 'zext' },
        Slot => { ll => '%Slot' }, CStr => { ll => 'i8*' }, Void => { ll => 'void' } );

    # signature($name) -> the C signature of Chalk::Native::$name (c: the C
    # function; ll and ext: how its result is read; args: each argument's LLVM
    # type), or undef for a name that is no Native function.
    sub signature ($name) {
        my ($fn) = ( $name // '' ) =~ /\AChalk::Native::(\w+)\z/ or return undef;
        my $sub = $FUNCTOR{subs}{$fn} or return undef;
        return { c => $sub->{c} // $fn, $C_TYPE{ $sub->{returns} }->%*, args => [ map { $C_TYPE{$_}{ll} } $sub->{args}->@* ] };
    }

    # names -> every Native function's name.
    sub names () { return sort keys $FUNCTOR{subs}->%* }
}

1;

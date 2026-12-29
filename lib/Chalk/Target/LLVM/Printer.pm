# ABOUTME: Prints T2's LLVM graph as a module's .ll text: its constants, globals, each
# ABOUTME: function's blocks (each node's to_ll), wrappers. It chooses nothing.
use 5.42.0;
use utf8;

package Chalk::Target::LLVM::Printer;

use Chalk::Target::LLVM::Runtime;

# THE CONVERSIONS T2 HAS, from>to: the builder asks here before it makes one
# (a program needing another falls back), the printer prints from it.
our %CONVERT = (
    'i64>double' => 'sitofp', 'i64>%Str' => 't2_i64_str', 'double>%Str' => 't2_num_str',
    '%Str>double' => 't2_str_num', 'i1>%Str' => 't2_bool_str', 'i64>%Slot' => 't2_box_i64',
    'double>%Slot' => 't2_box_num', '%Str>%Slot' => 't2_box_str', '%Slot>double' => 't2_slot_num',
    '%Slot>%Str' => 't2_slot_str_own', 'i1>i64' => 'zext', 'i1>double' => 't2_bool_num',
    '%Slot>i64' => 't2_slot_i64', '%Str>i64' => 't2_str_i64', 'double>i64' => 'fptosi',
    'i64>i1' => 't2_truth_i64', 'double>i1' => 't2_truth_num', '%Str>i1' => 't2_truth_str',
    '%Slot>i1' => 't2_truth_slot', 'i1>%Slot' => 't2_box_bool',
);

# THE NAME OF A STRING CONSTANT, its number after it: a program's @s<id>; a
# runtime class's (print_library) its own, as both are one module.
our $STR = '@s';

# The printer names each node, then writes one line (or a runtime call) per
# node. It chooses nothing: every type is already on the node.
sub print_module ($bld) {
    my $i = 0;
    $_->set_name('%v' . $i++) for map { $_->{nodes}->@* } $bld->{fn}{blocks}->@*;
    my @L = _strings($bld);   # the runtime goes at its head once the rest names what it reaches
    # each a %Scalar, its name an alias of the slot (the meta beside it)
    push @L, "$_.s = internal global %Scalar zeroinitializer", "$_ = internal alias %Slot, %Slot* getelementptr (%Scalar, %Scalar* $_.s, i32 0, i32 0)"
        for sort values +($bld->{globals} // {})->%*;
    # THE PROGRAM'S PACKAGE SCALARS BY NAME, for a string used as a reference
    # without strict refs (t2_symref).
    {
        my @add;
        my $n = 0;
        for my $name (sort grep { /\A[\w:]+::\w+\z/ && !/\Amy::/ } keys +($bld->{globals} // {})->%*) {
            my $len = byte_length($name);
            push @L, sprintf('@sym%d = private unnamed_addr constant [%d x i8] c"%s\00"', $n, $len + 1, $name);
            push @add, sprintf('  call void @t2_symtab_add(i8* getelementptr ([%d x i8], [%d x i8]* @sym%d, i64 0, i64 0), i64 %d, %%Slot* %s)', $len + 1, $len + 1, $n, $len, $bld->{globals}{$name});
            $n++;
        }
        push @L, 'define internal void @t2_symtab_init() {', @add, '  ret void', '}';
    }
    push @L, 'define internal i32 @program(i32 %argc, i8** %argv) {', _blocks($bld->{fn}{blocks}), '}', '';
    push @L, 'define i32 @main(i32 %argc, i8** %argv) {', '  %r = call i32 @t2_run(i32 %argc, i8** %argv, i32 (i32, i8**)* @program)', '  ret i32 %r', '}', '';
    # AN END BLOCK'S atexit(3) ENTRY: void(), its function called.
    if ( my @x = +($bld->{atexit} // [])->@* ) {
        push @L, "define internal void \@x_$_() {", "  %r = call %Slot $x[$_ - 1]()", '  ret void', '}', '' for 1 .. @x;
    }
    push @L, _functions($bld);
    state $runtime = Chalk::Target::LLVM::Runtime->new;
    my $program = join("\n", map { /\A\@/ ? Chalk::Target::LLVM::Runtime::headed($_) : $_ } @L);
    return join("\n", '; chalk T2: a graph typed in LLVM types, printed', $runtime->reached($program), $program);
}

# print_library($builder) -> a runtime class's functions (Lower's
# lower_library), its strings named by its class: no program, no runtime --
# the runtime's text is what it joins.
sub print_library ($bld) {
    die "T2: out of its slices (a package variable in a runtime class, which would be its own copy)\n"
        if +( $bld->{globals} // {} )->%*;
    ( my $id = $bld->{library} ) =~ s/\W+/_/g;
    local $STR = "\@si_${id}_";
    return join( "\n", "; chalk runtime: $bld->{library}", _strings($bld), _functions($bld) );
}

# _strings($builder) -> its string constants, and the box of each one it
# uses as a scalar.
sub _strings ($bld) {
    my @L;
    my $strs = $bld->{strs};
    for my $s (sort { $strs->{$a} <=> $strs->{$b} } keys %$strs) {
        my $len = byte_length($s);
        my $at  = $STR . $strs->{$s};
        push @L, sprintf('%s = private unnamed_addr constant [%d x i8] c"%s\00"', $at, $len + 1, _c($s));
        push @L, sprintf('%s.box = private constant %%Str { i8* getelementptr ([%d x i8], [%d x i8]* %s, i64 0, i64 0), i64 %d, i8 0 }', $at, $len + 1, $len + 1, $at, $len)
            if $bld->{boxed}{$s};
    }
    return @L;
}

# _functions($builder) -> the lines of each sub's function and its wrappers.
sub _functions ($bld) {
    my @L;
    my $strs = $bld->{strs};
    # EACH SUB A FUNCTION: `%Slot (%Slot %a0, ...)`, its blocks printed alike.
    for my $fn (sort { $a->{name} cmp $b->{name} } values +($bld->{funcs} // {})->%*) {
        my $i = 0;
        $_->set_name('%v' . $i++) for map { $_->{nodes}->@* } $fn->{blocks}->@*;
        push @L, "define internal %Slot $fn->{name}(" . join(', ', ( $fn->{closure} ? '%Array* %a0, %Slot** %env' : $fn->{list} ? '%Array* %a0' : map { "%Slot %a$_" } 0 .. $fn->{nargs} - 1 ),
                ( $fn->{self_arg} ? '%Slot %self' : () ) ) . ') {',
            _blocks($fn->{blocks}), '}', '';
        # (A CLOSURE OF A METHOD READING ITS FIELDS is called directly only,
        # its object handed to it: no wrapper.)
        next if $fn->{self_arg};
        if ($fn->{closure}) {   # its code value's entry: a list context gets a list
            my @cn = $fn->{listret} ? ('  ret %Slot %r') : ('  %rn = call %Slot @t2_list_of(%Slot %r, i1 %w)', '  ret %Slot %rn');
            push @L, "define internal %Slot $fn->{name}_cw(%Array* %args, %Slot** %env) {", '  %w = load i1, i1* @t2_want',
                "  %r = call %Slot $fn->{name}(%Array* %args, %Slot** %env)", @cn, '}', '';
            next;
        }
        # ITS WRAPPER (a method's entry) gives a list context a reference to a
        # list: the sub's own (a list return), or one of its one value.
        my @norm = $fn->{listret} ? ('  ret %Slot %r') : ('  %rn = call %Slot @t2_list_of(%Slot %r, i1 %w)', '  ret %Slot %rn');
        # A NAMED SUB'S CODE VALUE (`\&f`): its entry is its wrapper's, no cells.
        push @L, "define internal %Slot $fn->{name}_cw(%Array* %args, %Slot** %env) {",
            "  %r = call %Slot $fn->{name}_w(%Array* %args)", '  ret %Slot %r', '}', '' if $fn->{coderef};
        # A SIGNATURE'S ARITY, at a method call's entry: perl's die (the
        # call's site its last), the function not called.
        my @arity;
        if ($fn->{arity}) {
            my ($mn, $mx, $off) = $fn->{arity}->@*;
            my $nm = $fn->{pname};
            my $len = byte_length($nm);
            push @arity, sprintf('  %%aok = call i1 @t2_arity(%%Array* %%args, i64 %d, i64 %d, i64 %d, i8* getelementptr ([%d x i8], [%d x i8]* %s%d, i64 0, i64 0), i64 %d)',
                    $off // 0, $mn, $mx, $len + 1, $len + 1, $STR, $strs->{$nm}, $len),
                '  br i1 %aok, label %call, label %bad', 'bad:', '  ret %Slot zeroinitializer', 'call:';
        }
        # A METHOD'S INVOCANT, which may be a class's name: perl's die (with a
        # signature, at the method's own line, which the wire does not say: a stop).
        if ($fn->{method_of}) {
            my @s = map { my $l = byte_length($_); sprintf 'i8* getelementptr ([%d x i8], [%d x i8]* %s%d, i64 0, i64 0), i64 %d', $l + 1, $l + 1, $STR, $strs->{$_}, $l } $fn->{method_of}->@*;
            push @arity, "  %so.c = call %Str \@t2_str($s[0])", "  %so.m = call %Str \@t2_str($s[1])",
                ( $fn->{takes_sig} ? () : '  %so.at = load %Str, %Str* @t2_call_at' ), '  %so.s = call %Slot @t2_aget(%Array* %args, i64 0)',
                '  %so = call i1 @t2_self_ok(%Slot %so.s, %Str %so.c, %Str %so.m, %Str ' . ( $fn->{takes_sig} ? 'zeroinitializer' : '%so.at' ) . ', i1 0)',
                '  br i1 %so, label %self, label %noself', 'noself:', '  ret %Slot zeroinitializer', 'self:';
        }
        if ($fn->{list}) {   # @_ already an %Array
            push @L, "define internal %Slot $fn->{name}_w(%Array* %args) {", '  %w = load i1, i1* @t2_want', @arity,
                "  %r = call %Slot $fn->{name}(%Array* %args)", @norm, '}', '';
            next;
        }
        # ITS WRAPPER, a method's entry: @_ as an %Array, each argument its
        # element (undef past the end), held while the sub runs: the sub may
        # empty what its caller holds it in. A signature's arity perl checks.
        push @L, "define internal %Slot $fn->{name}_w(%Array* %args) {", '  %w = load i1, i1* @t2_want', @arity;
        if ($fn->{signature} && !@arity) {
            push @L, '  %n = call i64 @t2_alen(%Array* %args)', "  %ok = icmp eq i64 %n, $fn->{nargs}",
                '  br i1 %ok, label %call, label %bad', 'bad:',
                '  call void @t2_stop(i8* getelementptr ([68 x i8], [68 x i8]* @msg_arity, i64 0, i64 0), i64 67)',
                '  unreachable', 'call:';
        }
        push @L, "  %a$_ = call %Slot \@t2_aget(%Array* %args, i64 $_)", "  call void \@t2_dup(%Slot %a$_)" for 0 .. $fn->{nargs} - 1;
        push @L, "  %r = call %Slot $fn->{name}(" . join(', ', map { "%Slot %a$_" } 0 .. $fn->{nargs} - 1) . ')',
            ( map { "  call void \@t2_drop(%Slot %a$_)" } 0 .. $fn->{nargs} - 1 ),
            @norm, '}', '';
    }
    return @L;
}

sub _blocks ($blocks) {
    my @L;
    for my $blk (@$blocks) {
        push @L, "$blk->{label}:";
        push @L, map { '  ' . $_->to_ll } $blk->{nodes}->@*;
        my ($k, @t) = +($blk->{term} // ['ret'])->@*;
        push @L, $k eq 'unreachable' ? '  unreachable'
               : $k eq 'ret'    ? '  ret i32 0'
               : $k eq 'retval' ? '  ret %Slot ' . $t[0]->name
               : $k eq 'br'     ? "  br label %$t[0]{label}"
               :                    "  br i1 " . $t[0]->name . ", label %$t[1]{label}, label %$t[2]{label}";
    }
    return @L;
}

# byte_length($s) -> the bytes a string constant is: one a character, each
# below 0x100 (the wire hands bytes past ASCII over upgraded, as characters
# -- `use bytes` counted their internal encoding, two each: an lli type
# error). A wider character has no one byte: refused by name.
sub byte_length ($s) {
    die "T2: out of its slices (a string constant with a character past 0xFF)\n" if $s =~ /[^\x00-\xff]/;
    return length $s;
}

sub _c ($s) { $s =~ s/([^\x20-\x21\x23-\x5b\x5d-\x7e])/sprintf('\\%02X', ord $1)/ge; $s }

# A double's bits: a hex pattern as given (0x7FF0000000000000 is +Inf), else
# the value's -- which numifies "Inf" and "NaN" as perl does.
sub _double ($v) {
    return uc($v) =~ s/^0X/0x/r if $v =~ /\A0x[0-9a-f]{16}\z/i;
    return '0x' . uc unpack('H16', pack('d>', 0 + $v));
}

1;

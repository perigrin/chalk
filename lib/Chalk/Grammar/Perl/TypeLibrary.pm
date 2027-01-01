# ABOUTME: Function and operator type signatures for parse-time validation.
# ABOUTME: Consumed by TypeInference semiring; sits alongside KeywordTable and PrecedenceTable.
use 5.42.0;
use utf8;
use experimental 'class';
use Chalk::Grammar::Perl::CoreTable;
use Chalk::Grammar::TypedPerl;
use Chalk::MOP::Type;

class Chalk::Grammar::Perl::TypeLibrary {
    # Builtin function signatures: argument types, arity and return type, as
    # CORE.tpm declares them (CoreTable). The last of arg_types is for every
    # position after it too.
    #
    # THE BUILTINS THE PARSER CHECKS, and no other: a reading of the source that
    # one of these signatures does not allow is rejected. A builtin added here
    # would make the parser reject more.
    #
    # WHERE THE PARSER NEEDS ANOTHER ANSWER than CORE.tpm's, it is here, a field at
    # a time (undef: the field is not there):
    #   min_arity    the parser tells `push @a, $x` from (push @a), $x by what a
    #                call must have, and its actions have no operand to put in for
    #                a missing one ($_, @_): so more than perl asks for
    #   arg_types    perl makes the operand a whole number itself: a Num may stand there
    #   return_type  what the types of the IR hold today, until Flow reads
    #                CoreTable itself
    #   forms        BLOCK or EXPR first: see below
    my %CHECKED = (
        push    => { min_arity => 2 },
        pop     => { min_arity => 1 },
        shift   => { min_arity => 1 },
        unshift => { min_arity => 2 },
        splice  => { arg_types => [qw(Array Num Num List)] },

        # (of an array too, in perl; the parser has only ever let a hash by)
        keys   => { arg_types => ['Hash'] },
        values => { arg_types => ['Hash'] },
        each   => { arg_types => ['Hash'] },
        delete => { min_arity => 1, max_arity => 1, arg_types => ['Scalar'], return_type => 'Scalar' },
        exists => {},

        # (length(undef) is undef, perl 5.12 on: the operand is not made a
        # string first, which made it "" and the length 0. CORE.tpm says Int.)
        length  => { arg_types => ['List'], return_type => 'Maybe[Int]' },
        chomp   => {},
        chop    => {},
        chr     => { min_arity => 1 },
        ord     => {},
        join    => { min_arity => 2 },
        split   => { min_arity => 1, arg_types => [qw(Regex Str Num)] },
        sprintf => {},
        substr  => {},

        defined => { min_arity => 1 },
        ref     => { min_arity => 1 },
        scalar  => { arg_types => ['List'] },
        die     => {},
        warn    => {},

        # Two forms each (perlfunc): `eval BLOCK` / `eval EXPR` (a string to
        # compile) and `do BLOCK` / `do EXPR` (a file to run). A `{` after
        # either is the BLOCK: as EXPR an anonymous hash is no string, so the
        # expr form's Str rejects it. Their value is the block's or the
        # code's, so no return type is claimed.
        eval => { max_arity => undef, return_type => undef,
                  forms => { block => { min_arity => 1, arg_types => ['Code'] },
                             expr  => { min_arity => 0, arg_types => ['Str'] } } },
        do   => { max_arity => undef, return_type => undef,
                  forms => { block => { min_arity => 1, arg_types => ['Code'] },
                             expr  => { min_arity => 1, arg_types => ['Str'] } } },

        # No arguments at all: each is a term, so what follows is never its
        # operand -- `time - 1` is time() - 1, never time(-1).
        time      => {},
        times     => {},
        wantarray => { return_type => 'Scalar' },
        wait      => {},
        fork      => { return_type => undef },
        getppid   => {},

        bless => { return_type => 'Object' },

        # Two forms (perlfunc): `print LIST` and `print {FILEHANDLE} LIST`,
        # the block the filehandle, the LIST optional ($_ when it is empty).
        print => { return_type => 'Boolean',
                   forms => { block => { min_arity => 1, arg_types => ['Code', 'List'] },
                              expr  => { min_arity => 0, arg_types => ['List'] } } },
        say   => { return_type => 'Boolean',
                   forms => { block => { min_arity => 1, arg_types => ['Code', 'List'] },
                              expr  => { min_arity => 0, arg_types => ['List'] } } },

        return => { return_type => 'List' },

        # Block-first builtins. Each has TWO signatures (perlfunc), and `forms`
        # names them by the CallExpression alternatives that spell them:
        #   block  BLOCK LIST  (alts 2, 3)  no comma after the closing brace,
        #                                   and the LIST must be there, even
        #                                   as () -- perl: `map { 1 };` is a
        #                                   syntax error
        #   expr   EXPR, LIST  (alts 0, 1)  a comma between them; the LIST may
        #                                   be empty (`map 1;`)
        # So a brace after map/grep opens a BLOCK exactly when no comma
        # follows its close: the two readings never cover the same tokens.
        # sort's second form is `sort LIST`. The top-level entry, which the
        # IR's readers consult, stays the block form.
        map  => { min_arity => 2,
                  forms => { block => { min_arity => 2, arg_types => ['Code', 'List'] },
                             expr  => { min_arity => 1, arg_types => ['List'] } } },
        grep => { min_arity => 2,
                  forms => { block => { min_arity => 2, arg_types => ['Code', 'List'] },
                             expr  => { min_arity => 1, arg_types => ['List'] } } },
        sort => { min_arity => 1, arg_types => ['List'],
                  forms => { block => { min_arity => 2, arg_types => ['Code', 'List'] },
                             expr  => { min_arity => 1, arg_types => ['List'] } } },
    );

    # A parameter's type, as the parser asks for it: 'List' takes anything.
    sub _wants ($type) {
        return 'List' if !$type;
        my $name = Chalk::Grammar::TypedPerl::type($type)->name;
        return $name eq 'Unknown' ? 'List' : $name;
    }

    # The signature CORE.tpm's first declaration of $name gives.
    sub _signature ($name) {
        my $declared = Chalk::Grammar::Perl::CoreTable::declared($name);
        my @params   = grep { !$_->{invocant} } $declared->[0]{params}->@*;
        my ( $min, $slurpy ) = ( 0, false );
        for my $p (@params) {
            my $first = $p->{type}[0];
            my $list  = ref $first && $first->[0] eq 'List' || $first eq 'List';
            if    ($list)                                                                  { $slurpy = true }
            elsif ( !defined $p->{default} && !( ref $first && $first->[0] eq 'Optional' ) ) { $min++ }
        }
        my %signature = ( min_arity => $min, arg_types => [ map { _wants( $_->{type} ) } @params ],
            return_type => Chalk::Grammar::TypedPerl::returned_type($declared) );
        # (a named unary operator takes one operand, never a list, so
        # `defined $a, $b` is (defined $a), $b: a reading with more is rejected)
        $signature{max_arity} = scalar @params if !$slurpy && @params < 2;
        return \%signature;
    }

    my %BUILTIN_SIGNATURES;
    for my $name ( keys %CHECKED ) {
        my $signature = _signature($name);
        my $differs   = $CHECKED{$name};
        for my $field ( keys $differs->%* ) { $signature->{$field} = $differs->{$field} }
        for my $field ( keys $signature->%* ) { delete $signature->{$field} unless defined $signature->{$field} }
        $BUILTIN_SIGNATURES{$name} = $signature;
    }

    # Returns the signature hash for a builtin, or undef if not a builtin.
    sub get_builtin($name) {
        return $BUILTIN_SIGNATURES{$name};
    }

    # length_result($operand_type) -> the type of `length` of an operand of
    # this type: its Maybe[Int] is undef only for an undef operand, so an
    # operand that cannot be undef gives an Int. Unknown operand: Maybe[Int].
    sub length_result($operand_type) {
        my $maybe = $BUILTIN_SIGNATURES{length}{return_type};
        return $maybe if !defined $operand_type
            || Chalk::MOP::Type->named('Undef')->is_subtype( Chalk::MOP::Type->named($operand_type) );
        return Chalk::MOP::Type->named($maybe)->members->[0]->name;
    }

    # Returns true if the name is a known builtin function.
    sub has_builtin($name) {
        return exists $BUILTIN_SIGNATURES{$name} ? true : false;
    }

    # Returns true if $actual_type satisfies $required_type.
    # undef actual passes permissively (unknown type at parse time).
    # A 'List' requirement always passes -- see the flattening rule below.
    # For polymorphic types (Scalar, List — assigned to variables),
    # also pass when the required type is a subtype of actual, since the
    # variable could hold any value within its type at runtime.
    sub type_satisfies($actual_type, $required_type) {
        return true if !defined $actual_type;
        my ( $actual, $required ) = map { Chalk::MOP::Type->named($_) } $actual_type, $required_type;
        # Perl flattens any scalar/array/hash into list context at runtime.
        # Any concrete type satisfies a `List` position.
        return true if $actual->is_subtype($required) || $required->is('List');
        # Polymorphic supertype: Scalar satisfies Str (variable could hold Str at runtime)
        # but Str does NOT satisfy Int (concrete type mismatch)
        return true if $actual->is(qw(Scalar List)) && $required->is_subtype($actual);
        # Maybe[T] may be T at runtime (length's Maybe[Int] in substr's Num)
        my $of = $actual->members->[0];
        return $of != $actual && type_satisfies( $of->name, $required_type );
    }

    # Narrows a type based on evaluation context.
    # Complements type_satisfies (compatibility check) with context-based refinement.
    # type_satisfies answers "can X be used as Y?" while narrow_type answers
    # "what does X become when consumed in context C?"
    sub narrow_type($type, $context) {
        return $type unless defined $type && defined $context;
        if ($context eq 'Scalar') {
            return 'Int' if $type eq 'Array' || $type eq 'Hash';  # scalar(@arr) = count
            return 'Scalar' if $type eq 'List';
            return $type;  # already scalar-ish
        }
        if ($context eq 'Boolean') {
            return 'Boolean';
        }
        if ($context eq 'Void') {
            return undef;  # discard type info
        }
        # List context or unknown: keep as-is
        return $type;
    }

    # Binary operator signatures: operand types and result type, as CORE.tpm
    # declares them, for the operators the parser checks. Unknown is the result
    # of one that gives one of its operands (`&&`, `=`). Where another answer is
    # needed it is given here:
    #   % <=>  an integer, as B::SoN's rows say; CORE.tpm also has NaN's answers
    #   .. ... the range of a list, of whole numbers; CORE.tpm has the strings too
    #   =~     whether it matched; CORE.tpm has its captures, in list context
    #   x      of a string; CORE.tpm has a list's too
    my %BINARY_OP_SIGNATURES = map { $_ => {} } qw(+ - * / ** % . x == != < > <= >= <=> eq ne lt gt le ge cmp
        && || // and or xor & | ^ << >> isa =~ !~ .. ... =);
    my %BINARY_DIFFERS = (
        '%'   => { result => 'Int' },
        '<=>' => { result => 'Int' },
        '..'  => { left => 'Int', right => 'Int' },
        '...' => { left => 'Int', right => 'Int' },
        '=~'  => { result => 'Boolean' },
        'x'   => { left => 'Str', result => 'Str' },
    );
    for my $op ( keys %BINARY_OP_SIGNATURES ) {
        my $declared = Chalk::Grammar::Perl::CoreTable::declared( $op, 'infix' );
        my ( $left, $right ) = map { _wants( $_->{type} ) } $declared->[0]{params}->@*;
        $BINARY_OP_SIGNATURES{$op} = { left => $left, right => $right, result => Chalk::Grammar::TypedPerl::returned_type($declared),
            ( $BINARY_DIFFERS{$op} // {} )->%* };
    }

    # Returns the signature hash for a binary operator, or undef if unknown.
    sub get_binary_op($op) {
        return $BINARY_OP_SIGNATURES{$op};
    }

    # Unary operator signatures: operand type and result type, from CORE.tpm too.
    my %UNARY_OP_SIGNATURES = map { $_ => {} } qw(- + ! not ~), '\\';
    my %UNARY_DIFFERS = (
        # NOT NUMERIC ON A STRING: -"abc" is "-abc" (pp_negate), so a negation
        # is a Scalar, as B::SoN's Negate row says. CORE.tpm says Num.
        '-'  => { operand => 'Scalar', result => 'Scalar' },
        '\\' => { result => 'Ref' },   # (of a list, one of each)
    );
    for my $op ( keys %UNARY_OP_SIGNATURES ) {
        my $declared = Chalk::Grammar::Perl::CoreTable::declared( $op, 'prefix' );
        $UNARY_OP_SIGNATURES{$op} = { operand => _wants( $declared->[0]{params}[0]{type} ), result => Chalk::Grammar::TypedPerl::returned_type($declared),
            ( $UNARY_DIFFERS{$op} // {} )->%* };
    }

    # Returns the signature hash for a unary operator, or undef if unknown.
    sub get_unary_op($op) {
        return $UNARY_OP_SIGNATURES{$op};
    }

    # WHAT CORE.tpm HAS NO WORD FOR, of what an operator or a builtin gives for
    # operands of one kind (measured, and the same for pvm):
    #   whole       Ints give an Int where it declares a Num: 1 + 2, but not 1 / 2
    #   inf         what an infinite operand gives; for one with no `inf`, any number
    #   infs        what two of them may give as well: Inf - Inf is NaN
    #   keeps_text  text stays text: -"abc" is "-abc"
    #   step        its other operand is the Int 1
    #   for         [ types, what it gives for these ], apart from what it declares:
    #               length(undef) is undef, and ref of no reference is false
    my %GIVES = (
        'infix +'     => { whole => true, inf => ['Inf'], infs => ['NaN'] },
        'infix -'     => { whole => true, inf => ['Inf'], infs => ['NaN'] },
        'infix *'     => { whole => true, inf => [ 'Inf', 'NaN' ] },
        'infix %'     => { whole => true },
        'prefix -'    => { whole => true, inf => ['Inf'], keeps_text => true },
        'prefix ++'   => { whole => true, inf => ['Inf'], keeps_text => true, step => true },
        'prefix --'   => { whole => true, inf => ['Inf'], step => true },
        'named abs'   => { whole => true, inf => ['Inf'] },
        'named int'   => { inf => ['Inf'] },
        'named length' => { for => [ ['Undef'], ['Undef'] ] },
        'named ref'    => { for => [ [qw(Undef False Str DualVar Glob)], ['False'] ] },
    );

    # gives($op, $fixity) -> those facts of it, {} where CORE.tpm says it all.
    sub gives ( $op, $fixity ) { return $GIVES{"$fixity $op"} // {} }

    # WHAT A BUILTIN DOES TO THE ARRAY IT IS GIVEN FIRST: `takes` an element, which it gives; `adds` its operands
    # from that one on; and `grows` where the elements there stay where they are, as they do under push alone;
    # `holes`: an element may be there then and undef; and `empties`, an array or a hash, where it is given one.
    my %MOVES = (
        push       => { adds  => 1, grows => true },
        unshift    => { adds  => 1 },
        splice     => { adds  => 3 },
        shift      => { takes => true },
        pop        => { takes => true },
        set_arylen => { holes => true },
        undef      => { empties => true },
    );
    sub moves ($name) { return $MOVES{$name} }

    # THE METHODS THAT EVERY CLASS HAS, and what each gives; one that gives nothing is called by `use`.
    my %UNIVERSAL = ( can => [qw(CodeRef Undef False)], isa => ['Boolean'], DOES => ['Boolean'], VERSION => ['Scalar'], import => ['Undef'], unimport => ['Undef'] );
    sub universal ($name)       { return $UNIVERSAL{$name} }
    # WHICH MODULES GIVE THE PACKAGE THAT USES THEM NO SUB, of those that a program may use.
    my %NO_SUBS = map { ( $_ => true ) } qw(strict warnings utf8 feature experimental parent base mro);
    sub gives_subs ($module) { return !$NO_SUBS{$module} }
    sub finds_a_method ($name)  { return $name eq 'can' }

    # WHAT ONLY CONVERTS AN OBJECT, of the keys of `use overload`: an operator without a sub of its own then does what it
    # does to the text, the number or the truth that this gives.
    my %CONVERTS = map { ( $_ => true ) } '""', '0+', 'bool';
    sub converts ($key) { return $CONVERTS{$key} // false }

    # reads_as($op, $fixity) -> 'Num' or 'Str' where all that it reads is a number, or text, whatever it is given; undef
    # for any other: what is declared for more than one kind of operand looks at them.
    my %READS = map { ( $_ => 'Num' ) } qw(abs int sqrt);
    sub reads_as ( $op, $fixity ) {
        return $READS{$op} if $fixity eq 'named';
        my $declared = Chalk::Grammar::Perl::CoreTable::declared( $op, $fixity ) // return;
        return if $declared->@* != 1;
        my %kinds;
        for my $param ( ( $declared->[0]{params} // [] )->@* ) {
            for my $type ( ( $param->{type} // ['Scalar'] )->@* ) { $kinds{ ref $type ? 'Scalar' : $type =~ /\A(?:Int|Inf|NaN)\z/ ? 'Num' : $type } = true }
        }
        return if keys %kinds != 1;
        return $kinds{Num} ? 'Num' : $kinds{Str} ? 'Str' : undef;
    }

    # identity($op, $side) -> the value that an operator leaves its other operand as it is with, but for its type, on
    # its left (0) or its right (1): `0 + $x` is a conversion written by hand. undef where there is none.
    my %IDENTITY = ( '+' => [ '0', '0' ], '-' => [ undef, '0' ], '*' => [ '1', '1' ], '/' => [ undef, '1' ], '.' => [ '', '' ] );
    sub identity ( $op, $side ) { return ( $IDENTITY{$op} // [] )->[$side] }

    # leaves_text($name) -> does it write text whatever the variable had (chop), or leave what it does not cut (chomp)?
    sub leaves_text ($name) { return $name eq 'chop' }

    # THE METHODS OF A FILE HANDLE, which are IO::File's (perl 5.44): `as` the builtin that it calls with what it is
    # given, or what it `gives`, where that is one value; and which of its arguments it `fills`, the first is 1.
    my %OF_A_HANDLE = (
        ( map { ( $_ => {} ) } qw(
            autoflush blocking clearerr constant error fcntl fdopen flush format_formfeed format_line_break_characters
            format_lines_left format_lines_per_page format_name format_page_number format_top_name format_write formline
            getlines getpos input_line_number input_record_separator ioctl new_tmpfile open output_field_separator
            output_record_separator printflush setbuf setpos setvbuf stat sync ungetc untaint
        ) ),
        ( map { ( $_ => { as => $_ } ) } qw(binmode close eof fileno getc print printf say seek sysseek syswrite tell truncate) ),
        ( map { ( $_ => { as => $_, fills => 1 } ) } qw(read sysread) ),
        ( map { ( $_ => { fills => 2 } ) } qw(fcntl ioctl) ),
        ( map { ( $_ => { gives => ['Blessed[Ref[Glob]]', 'Undef'] } ) } qw(new new_from_fd) ),
        getline => { gives => [qw(Str Undef)] },
        gets    => { gives => [qw(Str Undef)] },
        opened  => { gives => ['Boolean'] },
        write   => { as    => 'print' },
    );
    sub of_a_handle ($method) { return $OF_A_HANDLE{$method} }

    # WHAT A TEST ASKS of its first operand, by its node or by what it calls: the name that Chalk::IR::Analysis::Flow::Type's
    # proved has for it, and how such a call is made. One that gives a name (`ref`) is a test of its own, that some
    # reference gives true, and with a name that it is compared with another: "reference eq".
    my %PROVES = (
        Defined                         => { test => 'defined' },
        RefType                         => { test => 'reference' },
        IsaOp                           => { test => 'class' },
        blessed                         => { test => 'blessed', by => 'builtin' },
        reftype                         => { test => 'reftype', by => 'builtin' },
        is_bool                         => { test => 'is_bool', by => 'builtin' },
        looks_like_number               => { test => 'looks_like_number', by => 'builtin' },
        'Scalar::Util::blessed'           => { test => 'blessed', by => 'direct' },
        'Scalar::Util::reftype'           => { test => 'reftype', by => 'direct' },
        'Scalar::Util::looks_like_number' => { test => 'looks_like_number', by => 'direct' },
        isa                             => { test => '->class', by => 'method' },
        can                             => { test => '->sub', by => 'method' },
    );
    sub proves ($name) { return $PROVES{$name} }
    # is_number_pattern($pattern, $flags) -> does all of it match the text of a number alone: a sign, digits, and a point
    # with digits after it? `\d` is the digits of every script but under /a.
    sub is_number_pattern ( $pattern, $flags ) {
        return false if $flags =~ /[mx]/;
        my $text = $flags =~ /a/ ? $pattern =~ s/\\d/[0-9]/gr : $pattern;
        # (each kind of digits made one letter, a pattern of constants tells the rest)
        return false if $text =~ /D/;
        $text =~ s/\[[0-9]-[0-9]\](?:\+|\{[0-9]+(?:,[0-9]*)?\})?/D/g;
        return $text =~ /\A(?:\^|\\A)(?:(?:\[(?:-\+?|\+-)\]|-|\\\+)\??)?D(?:\\\.D|\((?:\?:)?\\\.D\)\??)?(?:\$|\\[zZ])\z/ ? true : false;
    }

    # its_method($test) -> the method that a class of the program may have to answer that test itself, or undef.
    my %ITS_METHOD = ( class => 'isa', '->class' => 'isa', '->sub' => 'can' );
    sub its_method ($test) { return $ITS_METHOD{$test} }

    # reference_named($text) -> the kind of reference that `ref` and `reftype` give that name, or undef: `ref \my @a` is ARRAY.
    # (those of one kind have several names: a Scalar is a SCALAR, a REF, an LVALUE or a VSTRING)
    my %REFERENCE = ( ARRAY => 'Array', HASH => 'Hash', CODE => 'Code', GLOB => 'Glob', map { ( $_ => 'Scalar' ) } qw(SCALAR REF LVALUE VSTRING) );
    sub reference_named ($text) { return $REFERENCE{$text} }
    # may_be_a_reference($text) -> may `$x isa` that name be true of an object of any class, by what it refers to?
    my %OF_ANY_CLASS = map { ( $_ => true ) } keys %REFERENCE, qw(OBJECT REGEXP FORMAT IO);
    sub may_be_a_reference ($text) { return $OF_ANY_CLASS{$text} // false }

    # WHAT PERL FILLS a variable of its own with, by its name; undef for one that a program names.
    my %FILLED = (
        '@ARGV' => ['Str'], '%ENV' => ['Str'], '%SIG' => ['Str'], '%+' => ['Str'], '$@' => ['Str'], '$0' => ['Str'], '$!' => ['DualVar'],
        ( map { ( "\$$_" => [qw(Str Undef)] ) } 1 .. 9, '&', '+' ),
    );
    sub filled ($name) { return $FILLED{$name} }

    # Every operator each table describes. For the agreement test with
    # B::SoN's table (t/bootstrap/operator-table-agrees-with-b-son.t).
    sub binary_ops() { return sort keys %BINARY_OP_SIGNATURES }
    sub unary_ops()  { return sort keys %UNARY_OP_SIGNATURES }

    # ------------------------------------------------------------------
    # Operand types for the IR
    # ------------------------------------------------------------------
    #
    # THERE IS NO REAL OPERATOR/BUILTIN DISTINCTION. Measured against perl's
    # own optree: `length` is `<1> length`, `ord` is `<1> ord`, `x` is
    # `<2> repeat`, `.` is `<+> multiconcat`. The `<1>`/`<2>` markers are
    # ARITY, not category -- a "builtin" and an "operator" are the same kind of
    # thing, and `length` differs from `x` only in taking one argument instead
    # of two. Perl's own documentation of the split (perlop vs perlfunc) is a
    # SPELLING distinction: named-word operators are listed as functions and
    # punctuation ones as operators, but `x` and `repeat` are one op.
    #
    # This library keeps three tables only because they were populated by
    # three different parse paths and their entries have different SHAPES
    # (arg_types arrayref vs left/right vs operand). They are one signature
    # space, and the lookup below treats them as one: a position index over
    # whatever the entry calls its operands. Merging the tables outright is the
    # obvious follow-on and is deliberately NOT done here -- their readers
    # (get_builtin/get_binary_op/get_unary_op) are consumed by the parse layer,
    # and changing their shape is a separate change from giving the IR an
    # answer it currently lacks.
    #
    # IR op name -> the source-level name whose signature governs it. The
    # signature tables are keyed by SOURCE vocabulary (`length`, `eq`) because
    # that is what the parser sees; the IR is keyed by NODE vocabulary
    # (`Length`, `StrEq`). This is the one map between them, and it is the only
    # new fact needed to let the IR ask the same tables the parser asks --
    # rather than each IR-side consumer re-deriving the answer as its own
    # hand-kept op-name list.
    #
    # Deliberately PARTIAL. An op absent here yields undef and the caller
    # leaves the operand alone, so a missing entry is a MISSED coercion (a loud
    # GAP downstream) and never a wrong one.
    #
    # Every entry must name a node type the factory can actually build --
    # asserted by t/bootstrap/ir/typelibrary-is-the-coercion-authority.t. An
    # entry for a nonexistent node type reads as coverage while being
    # unreachable; `Ord` and `Chr` were exactly that, mapped here while no such
    # node type existed, until the test measured it.
    #
    # NOT the inverse of Actions.pm's %BINOP_MAP, which is many-to-one
    # (`&&`/`and` -> And, `&`/`&.` -> BitAnd) and so not invertible in general.
    my %IR_OP_SOURCE_NAME = (
        # One-argument ops.
        Length => 'length',

        # Two-argument ops. String comparison is (Str, Str) -> Boolean for every
        # member; Concat is (Str, Str) -> Str.
        StrEq  => 'eq',  StrNe  => 'ne',  StrLt => 'lt',
        StrGt  => 'gt',  StrLe  => 'le',  StrGe => 'ge',
        StrCmp => 'cmp',
        Concat => '.',

        # DIVIDE, AND ONLY DIVIDE, OF THE ARITHMETIC FAMILY. Perl's `/` is
        # float division as a matter of SEMANTICS -- 3/4 is 0.75, not 0 -- so
        # both operands are Num whatever the source wrote. `/` already carries
        # the (Num, Num) -> Num signature below; this line is the missing link
        # that lets `operand_repr_for_ir_op` reach it.
        #
        # ITS SIBLINGS STAY OUT FOR A MEASURED REASON, AND NOT THE ONE THIS
        # COMMENT FIRST GAVE. The original claim was that `+`, `-`, `*` are
        # "genuinely polymorphic in perl (Int+Int and Num+Num are both valid)".
        # That is FALSE: `"3" + "4"` is 7, `1 + "abc"` is 1 -- `+` numifies
        # both operands unconditionally, and %BINARY_OP_SIGNATURES has always
        # given `+ - * / % **` one shared (Num, Num) -> Num entry. What varies
        # between `1+2` and `1.5+2` is the RESULT representation (B::IV vs
        # B::NV), not the operand requirement, and this table answers the
        # operand question.
        #
        # They stay out because ADMITTING THEM WAS MEASURED AND BREAKS THE
        # GATE: 224 -> 184, worklist 3 -> 43. This table is not a passive
        # lookup -- it feeds `_required_operand_repr`, which drives
        # `_insert_str_coercions`, which MINTS Coerce nodes. Publishing a
        # requirement therefore changes the emitted graph rather than merely
        # recording an observation. See
        # docs/plans/2026-09-04-publishing-the-arithmetic-family-fails.md.
        #
        # `/` is admitted anyway because its requirement is additionally a
        # SEMANTIC one -- perl's division is float division, 3/4 is 0.75 -- and
        # the backend already enforces it, so publishing it aligns the table
        # with a rule the emitter was keeping to itself.
        #
        # The backend has always known this -- its Divide arm dies unless the
        # result repr is float, "If Num were ever mapped to an integral type,
        # this site must FAIL rather than quietly pick `sdiv`" -- so the
        # requirement existed as a BACKEND ASSERTION while being absent from
        # the table meant to publish it. Adding it here makes it an
        # OBSERVATION a narrowing pass can consume, rather than a rule only the
        # emitter enforces.
        Divide => '/',
    );

    # OBSERVATION-ONLY OPS: their operand requirements are real and readable,
    # but publishing them through %IR_OP_SOURCE_NAME would mint coercions and
    # break the gate (measured, 224 -> 184). They live here instead, reachable
    # only via `observed_operand_repr`.
    #
    # `+ - * **` numify both operands unconditionally -- measured, `"3" + "4"`
    # is 7 and `1 + "abc"` is 1 -- so `Num` is the honest observation even
    # though the RESULT representation varies (B::IV for 1+2, B::NV for
    # 1.5+2). `%` is the exception: 7.9 % 3 is 1, not 1.9, so perl truncates
    # both operands and its observation is `Int`.
    my %IR_OP_OBSERVED_NAME = (
        Add      => '+',
        Subtract => '-',
        Multiply => '*',
        Power    => '**',
        Modulo   => '%',

        # DELIBERATELY ABSENT -- BitAnd/BitOr/BitXor. Numeric `&` is
        # (Int, Int) -> Int while string-bitwise `&.` is a Str operator, and
        # BOTH lower to the same node type, so the NODE does not determine its
        # operand types and no single answer here is correct. Splitting the
        # node types is the fix; until then these decline, costing a coercion
        # opportunity rather than risking a wrong coercion.
        #
        # ALSO ABSENT -- Print. `print` is variadic with arg_types ['List'] BY
        # DESIGN, because perl flattens a LIST into it (`print @a`,
        # `print undef`, `print $ref` are all legal). The Print NODE's Str-only
        # contract is a different claim about a different thing; conflating them
        # would reject legal programs at parse time. See the `print @a` case in
        # t/corpus/mdtest/statements.md.
    );

    # IR ops whose operand position ACCEPTS A SET, not a single type. An
    # operand already in the set needs no conversion; one outside it is coerced
    # toward the signature's type as usual.
    #
    # There is exactly one entry, and it is a BRIDGE OVER A PRODUCER
    # CONFLATION rather than a fact about perl. Measured, perl's `length` is
    # STRICTLY Str -- `length(@a)` on a 3-element array is 1, not 3, because
    # @a goes to scalar context (3) and `length("3")` is 1. And `scalar(@a)`
    # is not an operator at all: its optree is a bare `<0> padav[@a] s`, the
    # array in scalar context, with no op of its own.
    #
    # Chalk's producer nonetheless mints a `Length` node for BOTH -- genuine
    # `length($str)` and @a-in-scalar-context (FromOptree.pm:1362, "scalar
    # context and yields the element count (a Length)"). So the IR node stands
    # for two unrelated source constructs, and its operand set looks
    # polymorphic ([Array ArrayRef Hash HashRef Str], which is what
    # TypedInvariant records) only because of that merge; the node is what is
    # overloaded. (Since audit 3 N12 `length` requires nothing of its operand
    # -- length(undef) is undef -- so no coercion is asked of a Length operand
    # and this set is not consulted for it today.)
    #
    # Without this bridge the element-count use reads as a Str position holding
    # an ArrayRef and gets stringified -- measured, that un-lowered eight
    # corpus cases while the Str arm of the same node kept working, so only the
    # aggregate half showed it.
    #
    # THE REAL FIX is to split the node: an element-count `Length` is a
    # different operator from a byte-length `Length`, exactly as `$#a` was
    # already split out for being Length-1 rather than Length. That is a
    # producer change. Until then this entry keeps the conflated node honest
    # instead of letting a signature answer for a construct it does not
    # describe.
    #
    # Note the parse-time table could not express a set anyway: type_satisfies
    # takes ONE required type, so widening arg_types would change every reader.
    my %IR_OP_ACCEPTED_REPRS = (
        # Length KEEPS the aggregates, deliberately. The producer split Count
        # out of it (93a2d12) so a post-split wire sends Count for
        # `scalar(@a)` -- but a PRE-split wire still sends Length, and this
        # loader reads JSON of unknown provenance. Measured: narrowing to Str
        # alone cost 10 cases against pin 8c15e32 (205 -> 195), every one a
        # Length node the older producer legitimately emits.
        #
        # The narrowing is the PRODUCER's to make, because it decides which
        # node to emit. The consumer stays permissive.
        # (and a scalar that may be undef, as is: perl's length of undef is
        # undef, and a Str coercion made it 0 -- audit 3, N12)
        Length => { map { $_ => 1 } qw(Array ArrayRef Hash HashRef Str Undef Scalar) },
        # Count is the aggregate half. `List` is the lattice parent over Array
        # and Hash: scalar(%h) is the key count and the answer is Int either
        # way, so the set spans both the concrete kinds and their parent.
        Count  => { map { $_ => 1 } qw(Array ArrayRef Hash HashRef List) },
    );

    # accepts_operand_repr($ir_op, $repr) -> true when the op takes this repr
    # as-is at any position, so no coercion is wanted.
    sub accepts_operand_repr($ir_op, $repr) {
        return false unless defined $repr;
        my $set = $IR_OP_ACCEPTED_REPRS{$ir_op} or return false;
        return $set->{$repr} ? true : false;
    }

    # operand_repr_for_ir_op($ir_op, $position) -> required repr, or undef.
    #
    # The coercion TARGET for one operand position of an IR node, read from the
    # same signature tables the parser uses. Returns undef when the op is not
    # mapped, its signature is unknown, or the position is unconstrained --
    # each of which means "no opinion", not "List". A coercion to List is not a
    # coercion, so 'List' reads as undef.
    #
    # $position is the operand's index in the SIGNATURE -- left is 0, right is
    # 1 -- and NOT its index in a node's inputs array. Those differ: a BinOp
    # node carries a leading control slot, so its left operand sits at
    # inputs[1]. Callers walking an inputs array must convert.
    #
    # A trailing 'List' in arg_types is variadic and covers all later positions,
    # matching how the parse-time checker reads the same table. That rule
    # applies ONLY to signatures that are actually variadic: `length` is
    # arg_types => ['Str'], one entry and not variadic, so it has no opinion
    # about a second operand it does not take. Extending the last entry
    # unconditionally would make this answer for positions the operator does
    # not have -- and an answer where there is no authority is exactly what
    # this accessor exists to avoid.
    sub operand_repr_for_ir_op($ir_op, $position) {
        my $name = $IR_OP_SOURCE_NAME{$ir_op} // return undef;

        my $want;
        if (my $sig = $BUILTIN_SIGNATURES{$name}) {
            my $args = $sig->{arg_types} // return undef;
            $want = $position <= $args->$#*  ? $args->[$position]
                  : _is_variadic($args)      ? $args->[-1]
                  :                            undef;
        }
        elsif (my $bin = $BINARY_OP_SIGNATURES{$name}) {
            $want = $position == 0 ? $bin->{left} : $bin->{right};
        }
        elsif (my $un = $UNARY_OP_SIGNATURES{$name}) {
            $want = $position == 0 ? $un->{operand} : undef;
        }

        return (defined $want && $want ne 'List') ? $want : undef;
    }

    # A builtin is variadic when its last argument slot is 'List' -- the
    # convention %BUILTIN_SIGNATURES already uses for the positions perl
    # flattens a list into (`print`, `join`, `sprintf`, `push`).
    sub _is_variadic($args) {
        return @$args && $args->[-1] eq 'List';
    }

    # The IR ops this library can answer for. Exposed so a test can assert
    # every entry names a node type that actually exists: an entry for a
    # nonexistent node is dead weight that reads as coverage, because no such
    # node is ever built and the entry can never be consulted.
    # observed_operand_repr($ir_op, $position) -> the repr this position is
    # OBSERVED to require, or undef for "nothing observes it".
    #
    # THE READ-ONLY TWIN OF `operand_repr_for_ir_op`, AND THE REASON THE TWO
    # ARE SEPARATE. That accessor looks passive and is not: its only consumer
    # is `Analysis::_required_operand_repr`, whose two callers both MUTATE THE
    # GRAPH -- `_insert_str_coercions` mints Coerce nodes, and the retire pass
    # removes them. Publishing a requirement there does not record a fact, it
    # changes the emitted IR.
    #
    # Measured: admitting the arithmetic family to %IR_OP_SOURCE_NAME took the
    # corpus gate 224 -> 184 and the worklist 3 -> 43, because most of the
    # newly-stamped nodes were coercions the change itself created. See
    # docs/plans/2026-09-04-publishing-the-arithmetic-family-fails.md.
    #
    # A narrowing pass needs those same facts with NO side effect: "what does
    # this position require?" is the input to choosing a machine
    # representation, and asking it must not rewrite the graph being analysed.
    # This is that channel. Nothing it answers causes a node to be minted, so
    # it is free to answer for ops the coercion authority declines.
    #
    # It reads the SAME signature tables, so the two cannot drift on the facts
    # -- only on which ops each is willing to speak for.
    sub observed_operand_repr($ir_op, $position) {
        # Ops the coercion authority already publishes: defer to it, so a
        # single source stays single.
        if (defined(my $shared = operand_repr_for_ir_op($ir_op, $position))) {
            return $shared;
        }

        my $name = $IR_OP_OBSERVED_NAME{$ir_op} // return undef;

        # MODULO TRUNCATES, so its observation is Int even though `%` shares
        # the (Num, Num) -> Num entry with the rest of the family. Measured:
        # 7.9 % 3 is 1, not 1.9 -- perl truncates BOTH operands before
        # dividing.
        #
        # Overridden HERE rather than by giving `%` its own
        # %BINARY_OP_SIGNATURES entry, because that hash is also read by the
        # parser and by the coercion authority; editing it is the same class of
        # change that took the corpus gate 224 -> 184. The observation channel
        # has no such reach, so the narrower fix is the safe one.
        return 'Int' if $name eq '%';

        my $sig  = $BINARY_OP_SIGNATURES{$name} // return undef;
        my $want = $position == 0 ? $sig->{left} : $sig->{right};

        # 'List' is not a coercion target and not an observation either -- it
        # says "this position accepts a sequence", which constrains no
        # representation.
        return undef if !defined $want || $want eq 'List';
        return $want;
    }

    sub ir_ops_with_signatures() {
        return sort keys %IR_OP_SOURCE_NAME;
    }

    # ------------------------------------------------------------------
    # The collision guard
    # ------------------------------------------------------------------
    #
    # A source name can legitimately appear in more than one table: `-` is both
    # binary subtraction and unary negation. That is ARITY OVERLOADING, and the
    # tables agree about the operand type, so the lookup order does not matter.
    #
    # A CONFLICT is when they disagree -- the same name carrying different
    # operand types in two tables. Then whichever table `operand_repr_for_ir_op`
    # happens to consult first silently decides, and the answer is arbitrary.
    # The accessor's whole contract is that it answers only where it has
    # authority, so an arbitrary answer is worse than none.
    #
    # This does not fire today. It exists because the shape that would cause it
    # is one edit away: the plan for this accessor originally proposed deriving
    # the IR map by inverting Actions.pm's %BINOP_MAP, which is many-to-one
    # (`&`/`&.` both -> BitAnd), and that inversion is what would pair
    # conflicting signatures under one name.

    # Operand types of a signature entry, whatever shape it is stored in.
    sub _operand_types($sig) {
        return $sig->{arg_types}->@* if $sig->{arg_types};
        return ($sig->{left}, $sig->{right}) if exists $sig->{left};
        return ($sig->{operand}) if exists $sig->{operand};
        return ();
    }

    # Two signatures conflict when they disagree about a shared operand
    # position. A position present in one and absent from the other is arity
    # overloading, not disagreement.
    sub _signatures_conflict($left, $right) {
        my @left  = _operand_types($left);
        my @right = _operand_types($right);
        my $shared = @left < @right ? @left : @right;
        for my $i (0 .. $shared - 1) {
            next unless defined $left[$i] && defined $right[$i];
            return true if $left[$i] ne $right[$i];
        }
        return false;
    }

    # _signature_conflict_for($name) -> a description of the conflict, or undef.
    sub _signature_conflict_for($name) {
        my @found = grep { defined $_->[1] } (
            [ builtin => $BUILTIN_SIGNATURES{$name}    ],
            [ binary  => $BINARY_OP_SIGNATURES{$name}  ],
            [ unary   => $UNARY_OP_SIGNATURES{$name}   ],
        );
        return undef if @found < 2;

        for my $i (0 .. $#found - 1) {
            for my $j ($i + 1 .. $#found) {
                next unless _signatures_conflict($found[$i][1], $found[$j][1]);
                return "$name: $found[$i][0] and $found[$j][0] tables disagree";
            }
        }
        return undef;
    }

    # Every conflict among the source names the IR map actually routes through.
    # Empty is the invariant; a non-empty result is a defect to fix at the
    # table, not to work around at the call site.
    sub signature_conflicts() {
        my @out;
        for my $ir_op (sort keys %IR_OP_SOURCE_NAME) {
            my $err = _signature_conflict_for($IR_OP_SOURCE_NAME{$ir_op});
            push @out, $err if defined $err;
        }
        return @out;
    }

    # deref_dies_of($sigil, $type, $strict) -> true where perl's rv2av, rv2hv
    # or rv2sv ($sigil @, %, $) of a value of type $type dies whatever takes
    # it: a reference of another kind ("Not an ARRAY reference"; qr// is a
    # REGEXP, which `$$r` reads), and under strict refs a string or a number.
    # Not undef (a store or a reference taken makes the aggregate), nor an
    # Object (`X->new`, `$self`: whatever they bless). B::SoN's
    # TypeLibrary::deref_dies_of, the same fact (audit 8 R1).
    my %DEREF_KIND = ( '@' => 'ArrayRef', '%' => 'HashRef', '$' => 'ScalarRef' );
    sub deref_dies_of($sigil, $type, $strict) {
        my $want = $DEREF_KIND{$sigil} // return false;
        return false if !defined $type;
        my $is    = Chalk::MOP::Type->named($type);
        my $below = sub (@names) { return grep { $is->is_subtype( Chalk::MOP::Type->named($_) ) } @names };
        return false if $below->($want) || $sigil eq '$' && $type eq 'Regex';
        return true if $below->(qw(ArrayRef HashRef ScalarRef CodeRef GlobRef Regex));
        return $strict && $below->(qw(Str Boolean)) ? true : false;
    }
}

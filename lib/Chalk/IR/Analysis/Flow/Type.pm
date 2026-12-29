# ABOUTME: A type inside Chalk::IR::Analysis::Flow: a SET of perl's types, so Int | ArrayRef stays both, with
# ABOUTME: True, False, Inf and NaN in it, which no graph names. Joined, taken apart by a test, and written.
use 5.42.0;
use utf8;
use experimental 'class';
no warnings 'experimental::class';

use Chalk::MOP::Type;

# Two types are one when they are one object: compare them with ==.
class Chalk::IR::Analysis::Flow::Type {
    field $bits :param :reader;

    # THE KINDS OF VALUE, a bit each, and no value is of two. A named type is the
    # kinds below it: every Int is a Num, so Num has Int's bits as well.
    my %BIT;
    my $bit = 1;
    for my $kind (qw(Undef False True int num Inf NaN str DualVar Glob ArrayRef HashRef CodeRef ScalarRef GlobRef ref),
        qw(Blessed[Ref[Array]] Blessed[Ref[Hash]] Blessed[Ref[Code]] Blessed[Ref[Scalar]] Blessed[Ref[Glob]] Regex blessed), 'several' )
    {
        $BIT{$kind} = $bit;
        $bit *= 2;
    }
    my $all = sub (@kinds) { my $b = 0; $b |= $BIT{$_} for @kinds; return $b };
    $BIT{Int}            = $all->(qw(True int));
    $BIT{Num}            = $all->(qw(Int num));
    $BIT{Str}            = $all->(qw(Num Inf NaN str));
    $BIT{Boolean}        = $all->(qw(True False));
    $BIT{'Blessed[Ref]'} = $all->( qw(Blessed[Ref[Array]] Blessed[Ref[Hash]] Blessed[Ref[Code]] Blessed[Ref[Scalar]] Blessed[Ref[Glob]] Regex blessed) );
    $BIT{Ref}            = $all->( qw(ArrayRef HashRef CodeRef ScalarRef GlobRef ref), 'Blessed[Ref]' );
    $BIT{Scalar}         = $all->(qw(Undef False Str DualVar Glob Ref));
    $BIT{List}           = $all->(qw(Scalar several));

    # The names a set is written by, a wider one before what is below it.
    my @NAMES = ( qw(List Scalar Ref Blessed[Ref]), qw(Str Num Int Boolean), qw(Undef False True Inf NaN DualVar Glob ArrayRef HashRef CodeRef ScalarRef GlobRef Regex),
        qw(Blessed[Ref[Array]] Blessed[Ref[Hash]] Blessed[Ref[Code]] Blessed[Ref[Scalar]] Blessed[Ref[Glob]]) );

    # The same types by CORE.tpm's names, and T1's.
    my %ALSO = ( Any => 'Scalar', BlessedRef => 'Blessed[Ref]', Object => 'blessed', '(str)' => 'str' );

    my %KEPT;

    sub _of ( $class, $b ) {
        # (all but False is all: Scalar's shorter name in a union)
        $b |= $BIT{False} if ( $b | $BIT{False} ) == $BIT{Scalar};
        return $KEPT{$b} //= $class->new( bits => $b );
    }

    # named(@names) -> the set of the types of those names; None is the empty one.
    sub named ( $class, @names ) {
        my $b = 0;
        for my $name (@names) {
            next if $name eq 'None';
            $b |= $BIT{ $ALSO{$name} // $name } // die "no type $name\n";
        }
        return $class->_of($b);
    }

    # declared($type) -> the set a type of CORE.tpm's is (Chalk::Grammar::TypedPerl's form of one).
    sub declared ( $class, $type ) {
        my $all = $class->named('None');
        for my $member ( $type->@* ) {
            my ( $name, $of ) = ref $member ? $member->@* : ($member);
            my $is = $name eq 'Maybe' ? $class->declared($of)->join( $class->named('Undef') ) : $class->named($name);
            $all = $all->join($is);
        }
        return $all;
    }

    my %LITERAL = ( undef => 'Undef', integer => 'Int', glob => 'Glob', ref => 'Ref', code => 'CodeRef', regex => 'Regex' );

    # literal($kind, $value) -> the least type that holds a constant: B::SoN's kind of it, and its text.
    # Text is a number only where it is what perl prints for a finite one: '007' is a Str.
    sub literal ( $class, $kind, $value ) {
        return $class->named( $value ? 'True' : 'False' ) if $kind eq 'boolean';
        return $class->named( $LITERAL{$kind} // die "no type for a constant of kind $kind\n" ) if $kind ne 'string' && $kind ne 'number';
        return $class->named('Str') if $value !~ /\A-?(?:0|[1-9][0-9]*)(?:\.[0-9]+)?(?:e[-+][0-9]+)?\z/;
        my $n = 0 + $value;
        return $class->named('Str') if $kind ne 'number' && "$n" ne $value;
        return $class->named( $n == int $n ? 'Int' : 'Num' );
    }

    method join ($other) { return $self->_of( $bits | $other->bits ) }

    # holds($other) -> every value of $other is in this.
    method holds ($other) { return ( $other->bits | $bits ) == $bits }

    # may_be(@names) -> is a value of one of these types in it?
    method may_be (@names) { return $bits & $self->named(@names)->bits ? true : false }

    method is_none () { return $bits == 0 }

    method _keep ($b) { return $self->_of( $bits & $b ) }
    method _drop ($b) { return $self->_of( ( $bits | $b ) ^ $b ) }

    # WHAT A TEST LEAVES of it, each member by itself. One that only partly fits stays whole:
    # an Int that is false is an Int still, though True is not in it.
    method if_defined () { return $self->_drop( $BIT{Undef} ) }
    method if_undef ()   { return $self->_keep( $BIT{Undef} ) }
    method if_true ()    { return $self->_drop( $BIT{Undef} | $BIT{False} ) }
    method if_false () {
        my $gone = $BIT{Ref} ^ $BIT{'Blessed[Ref]'};    # (an object may be false: bool can be overloaded)
        $gone |= $BIT{True} unless $bits & $BIT{int};
        return $self->_drop($gone);
    }
    method if_ref ()    { return $self->_keep( $BIT{Ref} ) }
    method if_no_ref () { return $self->_drop( $BIT{Ref} ) }

    # as_number -> the number each member is read as: undef, false, a glob and a reference give an Int.
    method as_number () {
        my $n = $bits & ( $BIT{Num} | $BIT{Inf} | $BIT{NaN} );
        $n |= $BIT{Int} if $bits & ( $BIT{Undef} | $BIT{False} | $BIT{Glob} | $BIT{Ref} );
        $n |= $BIT{Num} | $BIT{Inf} | $BIT{NaN} if $bits & ( $BIT{str} | $BIT{DualVar} );
        return $self->_of($n);
    }

    # as_string -> the text each member is read as: a Str is itself.
    method as_string () {
        my $s = $bits & $BIT{Str};
        $s = $BIT{Str} if $bits != $s;
        return $self->_of($s);
    }

    # text -> its largest members, as they are written in a union.
    method text () {
        my ( $left, @in ) = ( $bits, () );
        for my $name (@NAMES) {
            my $b = $BIT{$name};
            next if ( $left & $b ) != $b;
            push @in, $name;
            $left = ( $left | $b ) ^ $b;
        }
        for my $part (qw(int num str ref blessed several)) { push @in, "($part)" if $left & $BIT{$part} }
        return @in ? join( '|', sort @in ) : 'None';
    }

    # to_stamp -> the Chalk::MOP::Type a finished one is written as: what that lattice cannot say becomes wider.
    my %STAMP = ( True => 'Boolean', False => 'Boolean', Inf => 'Num', NaN => 'Num', 'Blessed[Ref]' => 'BlessedRef' );
    method to_stamp () {
        my $stamp = Chalk::MOP::Type->named('None');
        for my $name ( split /\|/, $self->text ) {
            my $is = $STAMP{$name} // ( $name =~ /\ABlessed/ ? 'BlessedRef' : $name eq '(blessed)' ? 'Object' : $name =~ /\A\(/ ? 'Scalar' : $name );
            $stamp = $stamp->join( Chalk::MOP::Type->named($is) ) unless $is eq 'None';
        }
        return $stamp;
    }
}

1;

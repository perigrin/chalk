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
    field $to   :param :reader;    # where its references lead: the number of a set of places
    field $names :param :reader;   # and which classes of the program its text may name: a set of their places

    # THE KINDS OF VALUE, a bit each, and no value is of two. A named type is the
    # kinds below it: every Int is a Num, so Num has Int's bits as well.
    my %BIT;
    my $bit = 1;
    for my $kind (qw(Undef False True int num Inf NaN str DualVar Glob ArrayRef HashRef CodeRef ScalarRef GlobRef ref),
        qw(Blessed[Ref[Array]] Blessed[Ref[Hash]] Blessed[Ref[Code]] Blessed[Ref[Scalar]] Blessed[Ref[Glob]] Regex blessed), qw(several container) )
    {
        $BIT{$kind} = $bit;
        $bit *= 2;
    }
    my $all = sub (@kinds) { my $set = 0; $set |= $BIT{$_} for @kinds; return $set };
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

    # SETS OF PLACES, each once, by its number: none, anywhere, and then those that were made.
    # A place is a number of Flow's own; anywhere takes in all of them.
    my ( $NOWHERE, $ANYWHERE ) = ( 0, 1 );
    my @SET = ( [], [] );
    my %SET;      # the places, joined with commas -> the number of the set
    my %UNION;    # two numbers -> that of their union
    sub _set (@places) {
        return $SET{ join ',', @places } //= do { push @SET, \@places; $#SET };
    }
    sub _union ( $x, $y ) {
        return $x if $x == $y || !$y || $x == $ANYWHERE;
        return $y if !$x || $y == $ANYWHERE;
        # (nearly all of them are of many places and one, that most often is there)
        return _with( $y, $SET[$x][0] ) if $SET[$x]->@* == 1;
        return _with( $x, $SET[$y][0] ) if $SET[$y]->@* == 1;
        ( $x, $y ) = ( $y, $x ) if $x > $y;
        return $UNION{"$x $y"} //= do {
            my %all = map { ( $_ => 1 ) } $SET[$x]->@*, $SET[$y]->@*;
            _set( sort { $a <=> $b } keys %all );
        };
    }

    # _with($set, $place) -> the set of its places, in order as they are, and that one.
    sub _with ( $set, $place ) {
        my $in = $SET[$set];
        my ( $low, $high ) = ( 0, scalar $in->@* );
        while ( $low < $high ) {
            my $middle = ( $low + $high ) >> 1;
            if   ( $in->[$middle] < $place ) { $low  = $middle + 1 }
            else                             { $high = $middle }
        }
        return $set if $low < $in->@* && $in->[$low] == $place;
        return _set( $in->@[ 0 .. $low - 1 ], $place, $in->@[ $low .. $in->$#* ] );
    }

    # (what stands among the classes for each that is called like a number)
    my $NUMBER  = -1;
    my $NUMBERS = _set($NUMBER);
    my %KEPT;
    my $LEADS = $BIT{Ref} | $BIT{container};

    my sub of ( $set, $to, $names ) {
        # (all but False is all: Scalar's shorter name in a union)
        $set |= $BIT{False} if ( $set | $BIT{False} ) == $BIT{Scalar};
        $to    = $NOWHERE unless $set & $LEADS;
        $names = $set & ( $BIT{int} | $BIT{num} ) ? $NUMBERS : $NOWHERE unless $set & ( $BIT{str} | $BIT{DualVar} );
        return $KEPT{"$set $to $names"} //= __PACKAGE__->new( bits => $set, to => $to, names => $names );
    }

    # ref_to($kind, $place) -> a reference of that kind to that place; container(@places) -> the array or hash itself.
    sub ref_to ( $class, $kind, $place ) { return of( $BIT{ $ALSO{$kind} // $kind }, _set($place), $NOWHERE ) }
    sub container ( $class, @places ) {
        return of( $BIT{container}, _set(@places), $NOWHERE ) if @places == 1;
        # (all at once: each set there ever was is kept, and one more place at a time makes as many of them)
        my %all = map { ( $_ => 1 ) } @places;
        return of( @places ? $BIT{container} : 0, _set( sort { $a <=> $b } keys %all ), $NOWHERE );
    }

    # naming(@places) -> it with its text naming one of these classes, or none of the program's.
    method naming (@classes) { return of( $bits, $to, _set(@classes) ) }
    # classes -> the places of those it may name, none of them where it may name any.
    method classes ()         { return grep { $_ != $NUMBER } $SET[$names]->@* }
    method names_any_class () { return $names == $ANYWHERE }
    # names_a_number -> may it name a class that is called like a number? named_like($other) -> it with the names of that.
    method names_a_number ()    { return $names == $ANYWHERE || !!grep { $_ == $NUMBER } $SET[$names]->@* }
    method named_like ($other)  { return of( $bits, $to, $other->names ) }

    # places -> where it may lead, none of them where it leads anywhere.
    method places ()         { return $SET[$to]->@* }
    method leads_anywhere () { return $to == $ANYWHERE }

    # kinds -> it without that.
    method kinds () { return of( $bits, $ANYWHERE, $ANYWHERE ) }

    # as_object -> what bless gives of it: objects, in the same places.
    my @BLESSED = map { [ $BIT{ $_->[0] }, $BIT{ $_->[1] } ] } ( map { [ $_ . 'Ref', "Blessed[Ref[$_]]" ] } qw(Array Hash Code Scalar Glob) ), [ 'ref', 'blessed' ];
    method as_object () {
        my $set = $bits & $BIT{'Blessed[Ref]'};
        for my $pair (@BLESSED) { $set |= $pair->[1] if $bits & $pair->[0] }
        return of( $set, $to, $NOWHERE );
    }

    # as_container -> the arrays and hashes its references lead to.
    method as_container () { return of( $bits & $LEADS ? $BIT{container} : 0, $to, $NOWHERE ) }

    # as_list -> the arrays and hashes that are values of a list in it; single -> what is one value.
    method as_list () { return of( $bits & $BIT{container}, $to, $NOWHERE ) }
    method single ()  { return $self->_drop( $BIT{several} | $BIT{container} ) }

    # named(@names) -> the set of the types of those names; None is the empty one.
    # A reference that only its kind is known of leads anywhere.
    sub named ( $class, @names ) {
        my $set = 0;
        for my $name (@names) {
            next if $name eq 'None';
            $set |= $BIT{ $ALSO{$name} // $name } // die "no type $name\n";
        }
        return of( $set, $ANYWHERE, $ANYWHERE );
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
        return $class->named( $value eq 'NaN' ? 'NaN' : 'Inf' ) if $kind eq 'number' && $value =~ /\A(?:-?Inf|NaN)\z/;
        return $class->named('Str') if $value !~ /\A-?(?:0|[1-9][0-9]*)(?:\.[0-9]+)?(?:e[-+][0-9]+)?\z/;
        my $n = 0 + $value;
        return $class->named('Str') if $kind ne 'number' && "$n" ne $value;
        return $class->named( $n == int $n ? 'Int' : 'Num' );
    }

    method join ($other) {
        return $self if $other == $self;
        return of( $bits | $other->bits, _union( $to, $other->to ), _union( $names, $other->names ) );
    }

    # without_nan -> it with no NaN of its own (text may still be one).
    method without_nan () { return $self->_drop( $BIT{NaN} ) }

    # holds($other) -> every value of $other is of a kind in this.
    method holds ($other) { return ( $other->bits | $bits ) == $bits }

    # may_be_an_object -> is an object of a `class` in it?
    method may_be_an_object () { return $bits & $BIT{blessed} ? true : false }

    # may_be(@names) -> is a value of one of these types in it?
    method may_be (@names) { return $bits & $self->named(@names)->bits ? true : false }

    method is_none () { return $bits == 0 }

    method _keep ($set) { return of( $bits & $set, $to, $names ) }
    method _drop ($set) { return of( ( $bits | $set ) ^ $set, $to, $names ) }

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

    # proved($test, $holds, $odd_class) -> what is left of it where that test holds, or fails, by the names of TypeLibrary's
    # proves. An object of a class named 0 is false for `ref` and `blessed`: is there one?
    my $OBJECT = $BIT{'Blessed[Ref]'};
    my $HANDLE = $BIT{Glob} | $BIT{GlobRef} | $OBJECT;
    my $NAMES  = $BIT{Str} | $BIT{DualVar} | $BIT{Inf} | $BIT{NaN};
    my %FITS   = (
        'an array'    => $HANDLE | $BIT{ArrayRef},
        'a hash'      => $HANDLE | $BIT{HashRef},
        'a scalar'    => $HANDLE | $BIT{ScalarRef} | $BIT{ref},
        'is called'   => $HANDLE | $NAMES | $BIT{CodeRef},
        'has methods' => $HANDLE | $NAMES,
    );
    method proved ( $test, $holds, $odd_class ) {
        return $holds ? $self->if_defined : $self->if_undef if $test eq 'defined';
        return $holds ? $self->if_true    : $self->if_false if $test eq 'true';
        return $holds ? $self->if_ref : $self->_drop( $odd_class ? $BIT{Ref} ^ $OBJECT : $BIT{Ref} ) if $test eq 'reference';
        return $holds ? $self->_keep($OBJECT) : $self->_drop( $odd_class ? 0 : $OBJECT ) if $test eq 'blessed';
        return $holds ? $self->_keep($OBJECT) : $self->_drop($OBJECT)                    if $test eq 'defined blessed';
        return $holds ? $self->_keep( $BIT{Boolean} ) : $self->_drop( $bits & $BIT{int} ? $BIT{False} : $BIT{Boolean} ) if $test eq 'is_bool';
        return $holds ? $self->_drop( $BIT{Undef} | $BIT{False} | $BIT{Glob} | $BIT{Ref} ^ $OBJECT ) : $self->_drop( $BIT{Num} | $BIT{Inf} | $BIT{NaN} )
            if $test eq 'looks_like_number';
        # (an operation that came back: perl dies of the others)
        return $self->_keep( $FITS{$test} // die "no test $test\n" );
    }
    # proved_kind($kind, $under, $holds) -> the same of `ref $x eq 'ARRAY'`, and of `reftype` ($under), which looks under
    # an object's class. A class may be named ARRAY: an object is not ruled out by `ref`.
    method proved_kind ( $kind, $under, $holds ) {
        my $its = $BIT{ $kind . 'Ref' };
        my $may = $under ? $BIT{"Blessed[Ref[$kind]]"} | $BIT{blessed} : $OBJECT;
        return $self->_keep( $its | $may ) if $holds;
        return $self->_drop( $under ? $its | $BIT{"Blessed[Ref[$kind]]"} : $its );
    }

    # if_may_name -> its members that a method may be called on and that are no objects: text and handles. No class is
    # named like a number.
    method if_may_name () { return $self->_keep( $BIT{str} | $BIT{DualVar} | $BIT{Glob} | $BIT{GlobRef} ) }
    # at_places(\@places, \%kind) -> its objects that are there: is one a `hash`, an `object` of a `class`, or something `other`?
    method at_places ( $places, $kind ) {
        my $may = $kind->{other} ? $OBJECT : ( $kind->{hash} ? $BIT{'Blessed[Ref[Hash]]'} : 0 ) | ( $kind->{object} ? $BIT{blessed} : 0 ) | $BIT{Regex};
        $may = ( $may | $BIT{'Blessed[Ref[Hash]]'} ) ^ $BIT{'Blessed[Ref[Hash]]'} if !$kind->{hash};
        my $gone = $OBJECT ^ ( $may & $OBJECT );
        return of( ( $bits | $gone ) ^ $gone, _set( $places->@* ), $names );
    }

    # as_number -> the number each member is read as: undef, false, a glob and a reference give an Int.
    method as_number () {
        my $n = $bits & ( $BIT{Num} | $BIT{Inf} | $BIT{NaN} );
        $n |= $BIT{Int} if $bits & ( $BIT{Undef} | $BIT{False} | $BIT{Glob} | $BIT{Ref} );
        $n |= $BIT{Num} | $BIT{Inf} | $BIT{NaN} if $bits & ( $BIT{str} | $BIT{DualVar} );
        return of( $n, $NOWHERE, $NOWHERE );
    }

    # as_string -> the text each member is read as: a Str is itself.
    method as_string () {
        my $s = $bits & $BIT{Str};
        return $self if $bits == $s;
        return of( $BIT{Str}, $NOWHERE, $ANYWHERE );
    }

    # text -> its largest members, as they are written in a union.
    method text () {
        my ( $left, @in ) = ( $bits, () );
        for my $name (@NAMES) {
            my $set = $BIT{$name};
            next if ( $left & $set ) != $set;
            push @in, $name;
            $left = ( $left | $set ) ^ $set;
        }
        for my $part (qw(int num str ref blessed several container)) { push @in, "($part)" if $left & $BIT{$part} }
        return @in ? join( '|', sort @in ) : 'None';
    }

    # to_stamp(@objects) -> the Chalk::MOP::Type a finished one is written as: what that lattice cannot say becomes wider.
    # An object of a `class` is one of @objects, or any where there are none.
    # (a variable that has a glob is a scalar)
    my %STAMP = ( Glob => 'Scalar', True => 'Boolean', False => 'Boolean', Inf => 'Num', NaN => 'Num', 'Blessed[Ref]' => 'BlessedRef' );
    method to_stamp (@objects) {
        my $stamp = Chalk::MOP::Type->named('None');
        for my $name ( split /\|/, $self->text ) {
            if ( $name eq '(blessed)' && @objects ) {
                $stamp = $stamp->join($_) for @objects;
                next;
            }
            my $is = $STAMP{$name} // ( $name =~ /\ABlessed/ ? 'BlessedRef' : $name eq '(blessed)' ? 'Object' : $name =~ /\A\(/ ? 'Scalar' : $name );
            $stamp = $stamp->join( Chalk::MOP::Type->named($is) ) unless $is eq 'None';
        }
        return $stamp;
    }
}

1;

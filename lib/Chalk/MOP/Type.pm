# ABOUTME: A type of perl's lattice as an object, one object a type: subtype, join, meet, a class's
# ABOUTME: object, a union of types. B::SoN and Chalk each have this file, the same but for the prefix.
use 5.42.0;
use utf8;
use experimental 'class';
no warnings 'experimental::class';

# Two types are one when they are one object: compare them with ==.
class Chalk::MOP::Type {
    field $name   :param :reader;
    field $parent :param :reader = undef;   # (a union has none: its members say what it is below)
    field $plain  :param = undef;           # (of a kind the tree has not: the type that holds it there)
    field $atoms  :param :reader = 0;       # the kinds of value that are all in it, a bit each

    my %TYPES;
    my @WIDEST;    # the types of one name, a wider one before what is in it

    # named($name) -> the type of that name; Maybe[T] is the union of T and Undef.
    sub named ( $class, $name ) {
        return $TYPES{$name} if $TYPES{$name};
        my ($of) = $name =~ /\AMaybe\[(.+)\]\z/;
        my $t = defined $of ? $TYPES{$of} : undef;
        $t = $t->maybe if $t;
        return $t if $t && $t->name eq $name;   # (Maybe[Scalar] is no name: a Scalar holds undef)
        die "Unknown type: $name\n";
    }

    # object($class, @ancestors) -> the type of $class's objects and its subclasses'.
    # What it inherits from, nearest first, is part of what it is: another
    # program's class of that name is another type.
    sub object ( $class, $name, @ancestors ) {
        return $TYPES{ join ' ', 'Object', $name, @ancestors } //= Chalk::MOP::Type::Object->new(
            name => "Object[$name]", class => $name, ancestors => \@ancestors,
            parent => @ancestors ? $class->object(@ancestors) : $TYPES{Object} );
    }

    # _union(@types) -> the type of a value of any of them. The plain ones join,
    # as they do alone; the objects of each class stay apart, up to 8.
    sub _union ( $class, @types ) {
        my $undef = $TYPES{Undef};
        my ( $plain, %of );
        for my $t ( map { $_->members->@* } @types ) {
            if ( $t == $undef || $t isa Chalk::MOP::Type::Object ) { $of{ $t->text } = $t; next }
            $plain = $plain ? $plain->join($t) : $t;
        }
        my @all = ( ( values %of ), $plain ? $plain : () );
        my @widest;
        for my $t (@all) { push @widest, $t unless grep { $_ != $t && $t->is_subtype($_) } @all }
        return $widest[0] if @widest == 1;
        my $union = $class->_of_members(@widest);
        return @widest > 8 ? $union->plain : $union;
    }

    # either(@types) -> the type of a value of any of them, each kind kept: Int|ArrayRef. (join gives the least type
    # of the tree above two plain ones, Scalar; an analysis that is to keep both asks for this.) The objects of more
    # than 8 classes are any class's.
    sub either ( $class, @types ) {
        my @members = map { $_->members->@* } @types;
        my $left    = 0;
        $left |= $_->atoms for @members;
        my %of = map { ( $_->text => $_ ) } grep { $_ isa Chalk::MOP::Type::Object } @members;
        $left |= $TYPES{Object}->atoms if keys %of > 8;
        my $any_object = ( $left | $TYPES{Object}->atoms ) == $left;
        my @all        = grep { !$any_object } values %of;
        my @widest;
        for my $t (@all) { push @widest, $t unless grep { $_ != $t && $t->is_subtype($_) } @all }
        for my $t (@WIDEST) {
            my $set = $t->atoms;
            next if ( $left | $set ) != $left;
            push @widest, $t;
            $left ^= $set;
        }
        return $TYPES{None} if !@widest;
        return $widest[0]   if @widest == 1;
        return $class->_of_members(@widest);
    }

    # _of_members(@types) -> the one union of them, none below another.
    sub _of_members ( $class, @widest ) {
        my $undef = $TYPES{Undef};
        my @kept  = sort { ( $a == $undef ) <=> ( $b == $undef ) || $a->text cmp $b->text } @widest;
        my @names = map { $_->name } grep { $_ != $undef } @kept;
        my $name  = join '|', @names;
        $name = "Maybe[$name]" if @names < @kept;
        my $text = @names > 1 || grep( { $_ isa Chalk::MOP::Type::Object } @kept ) ? join( '|', map { $_->text } @kept ) : $name;
        my $all = 0;
        $all |= $_->atoms for @kept;
        return $TYPES{$text} //= Chalk::MOP::Type::Union->new( name => $name, text => $text, members => \@kept, atoms => $all );
    }

    method members () { return [$self] }

    # text -> what it is written as on the wire, and kept by.
    method text () { return $name }

    # is_several -> is it a union of plain kinds, as Int|ArrayRef?
    method is_several () { return false }

    # plain -> the nearest type of the lattice below: Object for a class's, Boolean for True.
    method plain () { return $plain // $self }

    # is_subtype($of) -> $self is $of or below it.
    method is_subtype ($of) {
        return ( $atoms | $of->atoms ) == $of->atoms;
    }

    # join($other) -> the least type both are below. (A tree, so there is one.)
    method join ($other) {
        return $other if $self->is_subtype($other);
        return $self  if $other->is_subtype($self);
        return $self->either( $self, $other ) if $self->is_several || $other->is_several;
        return $self->_union( $self, $other ) if grep { $_ isa Chalk::MOP::Type::Object } $self->members->@*, $other->members->@*;
        return $other->join($self) if $other->members->@* > 1;
        my ( $undef, $scalar ) = @TYPES{qw(Undef Scalar)};
        return $other->maybe if $self == $undef  && $other->is_subtype($scalar);
        return $self->maybe  if $other == $undef && $self->is_subtype($scalar);
        my $t = $parent;
        $t = $t->parent until $other->is_subtype($t);
        return $t;
    }

    # meet($other) -> the greatest type below both; None when no value is of both.
    method meet ($other) {
        return $self  if $self->is_subtype($other);
        return $other if $other->is_subtype($self);
        return $self->_in_both($other) if $self->is_several || $other->is_several;
        return $other->meet($self) if $other->members->@* > 1;
        return $TYPES{None};
    }

    # _in_both($other) -> the type of the values that are in both. (meet of Int and Boolean is None, as it was before
    # True was a type; here it is True.)
    method _in_both ($other) {
        my @objects = grep { $_ isa Chalk::MOP::Type::Object && $_->is_subtype($other) } $self->members->@*;
        push @objects, grep { $_ isa Chalk::MOP::Type::Object && $_->is_subtype($self) } $other->members->@*;
        return $self->either( @objects, Chalk::MOP::Type->new( name => '(both)', atoms => $atoms & $other->atoms ) );
    }

    # is(@names) -> is this the type of one of these names? A class's object is an Object.
    method is (@names) {
        my $plain = $self->plain->name;
        for my $n (@names) { return true if $n eq $plain }
        return false;
    }

    # maybe -> the union with Undef; a type that already holds undef is itself.
    method maybe () {
        my $undef = $TYPES{Undef};
        return $self if $undef->is_subtype($self);
        return $undef if $self == $TYPES{None};
        return $self->is_several ? $self->either( $self, $undef ) : $self->_union( $self, $undef );
    }

    # What Sereal writes of a type, and the type it reads back. A string, never
    # a type inside a type: Sereal thaws a type met again there to its bare parts.
    method FREEZE ($serializer) { return $self->text }

    sub THAW ( $class, $serializer, $text ) {
        return $TYPES{$text} if $TYPES{$text};
        return $class->named($text) unless $text =~ /\||\AObject /;
        return $class->either( map { /\AObject (.+)\z/ ? $class->object( split / /, $1 ) : $class->named($_) } split /\|/, $text );
    }

    # THE LATTICE, each type under its parent: a tree, with Unknown at the top.
    # None is below every type.
    #
    # Boolean is under Scalar, not Str: every string operation works on a
    # boolean, but `false` read as a string is "", which is no Num's string, so
    # Str does not contain it (perl-type-system-formal.md: "Scalar contains
    # values that belong neither to Str nor to Num - including Boolean").
    #
    # BlessedRef is any blessed reference. Object is the class feature's
    # instance (reftype OBJECT). qr// is blessed, reftype REGEXP: a Regex, not
    # an Object.
    #
    # LValueRef is \substr: it aliases a range, not a whole scalar.
    #
    # Code, Glob, IO and Format sit at the top because no narrower place has been
    # shown, not because one was ruled out: joining one of them with anything else
    # gives Unknown, which says nothing about the program.
    #
    # A value may be represented as its type is, or as any subtype of it is (a Str
    # as a Num's double, where only Nums flow). That is T2's choice, not the IR's.
    #
    # THE KINDS. Each type of the tree has a kind of its own, a value that is in none of the types below it, and has all
    # of theirs; a union has its members'. No value is of two kinds. A type is below another if that has all its kinds:
    # in the tree, that is to stand below it there. Some kinds are a type the tree has not, each with the type it is
    # given as to a pass that asks by name:
    #
    # True is an Int as well as a Boolean: perl's true is 1, its false is "". Boolean is these two and no more.
    # Inf and NaN are no Num: CORE.tpm writes Num|Inf for what may be infinite. As text they are a Str.
    # Blessed[Ref[Hash]] is a blessed hash, which is not an object of a `class`.
    my @tree = (
        [ List       => 'Unknown' ],    [ Code    => 'Unknown' ], [ Glob => 'Unknown' ], [ IO => 'Unknown' ], [ Format => 'Unknown' ],
        [ Scalar     => 'List' ],       [ Array   => 'List' ], [ Hash => 'List' ], [ Void => 'List' ],
        [ Undef      => 'Scalar' ],     [ Str     => 'Scalar' ], [ Boolean => 'Scalar' ], [ DualVar => 'Scalar' ], [ Ref => 'Scalar' ],
        [ Num        => 'Str' ],        [ VString => 'Str' ], [ Int => 'Num' ],
        [ BlessedRef => 'Ref' ],        [ Object  => 'BlessedRef' ], [ Regex => 'BlessedRef' ],
        [ ScalarRef  => 'Ref' ],        [ ArrayRef => 'Ref' ], [ HashRef => 'Ref' ], [ CodeRef => 'Ref' ], [ GlobRef => 'Ref' ],
        [ LValueRef  => 'ScalarRef' ],
    );
    my @apart = (
        [ True => 'Boolean', 'Boolean' ], [ False => 'Boolean', 'Boolean' ], [ Inf => 'Str', 'Num' ], [ NaN => 'Str', 'Num' ],
        ( map { [ "Blessed[Ref[$_]]" => 'BlessedRef', 'BlessedRef' ] } qw(Array Hash Code Scalar Glob) ),
    );
    my %above = map { ( $_->[0] => $_->[1] ) } @tree, @apart;
    my %has;
    my $bit = 1;
    for my $name ( 'Unknown', map { $_->[0] } @tree, @apart ) {
        next if $name eq 'Boolean';
        for ( my $in = $name; $in; $in = $above{$in} ) { $has{$in} |= $bit }
        if ( $name eq 'True' ) { $has{$_} |= $bit for qw(Int Num Str) }
        $bit *= 2;
    }
    $TYPES{None}    = Chalk::MOP::Type->new( name => 'None' );
    $TYPES{Unknown} = Chalk::MOP::Type->new( name => 'Unknown', atoms => $has{Unknown} );
    for my $pair ( @tree, @apart ) {
        my ( $name, $in, $as ) = $pair->@*;
        $TYPES{$name} = Chalk::MOP::Type->new( name => $name, parent => $TYPES{$in}, atoms => $has{$name}, plain => $as ? $TYPES{$as} : undef );
    }
    # (Int before Boolean: the two together are False|Int)
    @WIDEST = map { $TYPES{$_} } qw(Unknown List Scalar Ref BlessedRef ScalarRef Str Num Int Boolean);
    my %first = map { ( $_->name => true ) } @WIDEST;
    push @WIDEST, map { $TYPES{$_} } grep { !$first{$_} } map { $_->[0] } @tree, @apart;
}

# An object of a class, or of one below it.
class Chalk::MOP::Type::Object :isa(Chalk::MOP::Type) {
    field $class     :param :reader;
    field $ancestors :param;

    method text ()  { return join ' ', 'Object', $class, $ancestors->@* }
    method plain () { return $self->named('Object') }

    # is_subtype($of) -> $of has the objects of every class, or of this one or of one it inherits from.
    method is_subtype ($of) {
        my $any = $self->named('Object');
        return true if $any->is_subtype($of);
        for ( my $t = $self; $t != $any; $t = $t->parent ) {
            return true if grep { $_ == $t } $of->members->@*;
        }
        return false;
    }
}

# A value of any of its members: plain types, objects of classes, and Undef.
class Chalk::MOP::Type::Union :isa(Chalk::MOP::Type) {
    field $members :param :reader;
    field $text    :param :reader;

    method is_several () {
        return 1 < grep { $_->name ne 'Undef' && !( $_ isa Chalk::MOP::Type::Object ) } $members->@*;
    }

    method plain () {
        my $plain = $self->named('None');
        $plain = $plain->join( $_->plain ) for $members->@*;
        return $plain;
    }

    method is_subtype ($of) {
        return true if $self == $of;
        return ( grep { !$_->is_subtype($of) } $members->@* ) ? false : true;
    }

    method join ($other) {
        return $other if $self->is_subtype($other);
        return $self  if $other->is_subtype($self);
        return $self->either( $self, $other ) if $self->is_several || $other->is_several;
        return $self->_union( $self, $other ) if grep { $_ isa Chalk::MOP::Type::Object } $members->@*, $other->members->@*;
        my ( $t, $undef ) = $members->@*;
        my ($o) = $other->members->@*;
        return $t->join($o)->maybe;
    }

    method meet ($other) {
        return $self  if $self->is_subtype($other);
        return $other if $other->is_subtype($self);
        return $self->_in_both($other) if $self->is_several || $other->is_several;
        my $meet = $self->named('None');
        $meet = $meet->join( $_->meet($other) ) for $members->@*;
        return $meet;
    }
}

1;

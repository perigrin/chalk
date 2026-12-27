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

    my %TYPES;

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
        my @kept = sort { ( $a == $undef ) <=> ( $b == $undef ) || $a->text cmp $b->text } @widest;
        my $name = join '|', map { $_->name } grep { $_ != $undef } @kept;
        $name = "Maybe[$name]" if grep { $_ == $undef } @kept;
        my $text  = ( grep { $_ isa Chalk::MOP::Type::Object } @kept ) ? join( '|', map { $_->text } @kept ) : $name;
        my $union = $TYPES{$text} // Chalk::MOP::Type::Union->new( name => $name, text => $text, members => \@kept );
        return $union->plain if @kept > 8;
        return $TYPES{$text} = $union;
    }

    method members () { return [$self] }

    # text -> what it is written as on the wire, and kept by.
    method text () { return $name }

    # plain -> the nearest type of the lattice below: Object for a class's.
    method plain () { return $self }

    # is_subtype($of) -> $self is $of or below it.
    method is_subtype ($of) {
        return true if $self == $of || $self == $TYPES{None};
        return ( grep { $self->is_subtype($_) } $of->members->@* ) ? true : false if $of->members->@* > 1;
        for ( my $t = $parent; $t; $t = $t->parent ) {
            return true if $t == $of;
        }
        return false;
    }

    # join($other) -> the least type both are below. (A tree, so there is one.)
    method join ($other) {
        return $other if $self->is_subtype($other);
        return $self  if $other->is_subtype($self);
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
        return $other->meet($self) if $other->members->@* > 1;
        return $TYPES{None};
    }

    # is(@names) -> is this the type of one of these names? A class's object is an Object.
    method is (@names) {
        my $plain = $self->plain->name;
        for my $n (@names) { return true if $n eq $plain }
        return false;
    }

    # maybe -> the union with Undef; a type that already holds undef is itself.
    method maybe () {
        return $self if $TYPES{Undef}->is_subtype($self);
        return $TYPES{Undef} if $self == $TYPES{None};
        return $self->_union( $self, $TYPES{Undef} );
    }

    # What Sereal writes of a type, and the type it reads back. A string, never
    # a type inside a type: Sereal thaws a type met again there to its bare parts.
    method FREEZE ($serializer) { return $self->text }

    sub THAW ( $class, $serializer, $text ) {
        return $TYPES{$text} if $TYPES{$text};
        return $class->named($text) unless $text =~ /(?:\A|\|)Object /;
        return $class->_union( map { /\AObject (.+)\z/ ? $class->object( split / /, $1 ) : $class->named($_) } split /\|/, $text );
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
    $TYPES{$_} = Chalk::MOP::Type->new( name => $_ ) for qw(Unknown None);
    for my $pair (
        [ List       => 'Unknown' ],    [ Code    => 'Unknown' ], [ Glob => 'Unknown' ], [ IO => 'Unknown' ], [ Format => 'Unknown' ],
        [ Scalar     => 'List' ],       [ Array   => 'List' ], [ Hash => 'List' ], [ Void => 'List' ],
        [ Undef      => 'Scalar' ],     [ Str     => 'Scalar' ], [ Boolean => 'Scalar' ], [ DualVar => 'Scalar' ], [ Ref => 'Scalar' ],
        [ Num        => 'Str' ],        [ VString => 'Str' ], [ Int => 'Num' ],
        [ BlessedRef => 'Ref' ],        [ Object  => 'BlessedRef' ], [ Regex => 'BlessedRef' ],
        [ ScalarRef  => 'Ref' ],        [ ArrayRef => 'Ref' ], [ HashRef => 'Ref' ], [ CodeRef => 'Ref' ], [ GlobRef => 'Ref' ],
        [ LValueRef  => 'ScalarRef' ],
    ) {
        $TYPES{ $pair->[0] } = Chalk::MOP::Type->new( name => $pair->[0], parent => $TYPES{ $pair->[1] } );
    }
}

# An object of a class, or of one below it.
class Chalk::MOP::Type::Object :isa(Chalk::MOP::Type) {
    field $class     :param :reader;
    field $ancestors :param;

    method text ()  { return join ' ', 'Object', $class, $ancestors->@* }
    method plain () { return $self->named('Object') }
}

# A value of any of its members: a plain type or none, objects of classes, and Undef.
class Chalk::MOP::Type::Union :isa(Chalk::MOP::Type) {
    field $members :param :reader;
    field $text    :param :reader;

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
        return $self->_union( $self, $other ) if grep { $_ isa Chalk::MOP::Type::Object } $members->@*, $other->members->@*;
        my ( $t, $undef ) = $members->@*;
        my ($o) = $other->members->@*;
        return $t->join($o)->maybe;
    }

    method meet ($other) {
        return $self  if $self->is_subtype($other);
        return $other if $other->is_subtype($self);
        my $meet = $self->named('None');
        $meet = $meet->join( $_->meet($other) ) for $members->@*;
        return $meet;
    }
}

1;

# ABOUTME: The values of a list inside Chalk::IR::Analysis::Flow, a type to a position: those that are there,
# ABOUTME: those that may be absent, and a rest. What shift, push and a write by an index make of one.
use 5.42.0;
use utf8;
use experimental 'class';
no warnings 'experimental::class';

use Chalk::IR::Analysis::Flow::Type;

# Two lists are one when they are one object: compare them with ==.
class Chalk::IR::Analysis::Flow::List {
    field $sure :param :reader;    # how many positions every such list has
    field $at   :param :reader;    # [ the type at each position ]
    field $rest :param :reader;    # what each value after them has; None where there is none
    field $kind :param = 'known';  # or 'none', no list so far; or 'any', of which nothing is known

    my $POSITIONS = 8;             # (part of the algorithm: another number gives other types)
    my $NONE      = Chalk::IR::Analysis::Flow::Type->named('None');
    my $UNDEF     = Chalk::IR::Analysis::Flow::Type->named('Undef');
    my $NO_LIST   = __PACKAGE__->new( sure => 0, at => [], rest => $NONE, kind => 'none' );
    my $ANY       = __PACKAGE__->new( sure => 0, at => [], rest => $NONE, kind => 'any' );
    my %KEPT;

    sub none ($class) { return $NO_LIST }
    sub any ($class)  { return $ANY }

    # of($sure, \@types, $rest) -> the list with these positions, of which the first $sure are always there.
    sub of ( $class, $sure, $types, $rest ) {
        my @at    = $types->@*;
        my $after = $rest;
        while ( @at > $POSITIONS ) { $after = $after->join( pop @at ) }
        my $there = $sure > @at ? scalar @at : $sure;
        my $name  = join ' ', $there, map { join '.', $_->bits, $_->to, $_->names } @at, $after;
        return $KEPT{$name} //= $class->new( sure => $there, at => \@at, rest => $after );
    }

    method is_none ()  { return $kind eq 'none' }
    method is_known () { return $kind eq 'known' }

    # has($n) -> what a value at that position is, where there is one; may_lack($n) -> need there be none?
    method has ($n)      { return $n < $at->@* ? $at->[$n] : $rest }
    method may_lack ($n) { return $n >= $sure }
    # value($n) -> the same with Undef, where it may be absent.
    method value ($n) { return $n < $sure ? $at->[$n] : $self->has($n)->join($UNDEF) }
    # is_exact -> has every such list the same length?
    method is_exact () { return $sure == $at->@* && $rest->is_none }
    # each -> what any of its values is.
    method each () {
        my $all = $rest;
        $all = $all->join($_) for $at->@*;
        return $all;
    }

    method join ($other) {
        return $self if $other == $self || $other->is_none || $kind eq 'any';
        return $other if $kind eq 'none' || !$other->is_known;
        my $most = $at->@* > $other->at->@* ? $at->@* : $other->at->@*;
        my @both = map { $self->has($_)->join( $other->has($_) ) } 0 .. $most - 1;
        return __PACKAGE__->of( $sure < $other->sure ? $sure : $other->sure, \@both, $rest->join( $other->rest ) );
    }

    # then($other) -> this one with the other after it, for each length this may have.
    method then ($other) {
        return $self  if $kind ne 'known' && !$other->is_none;
        return $other if !$other->is_known;
        my @all   = $at->@*;
        my $after = $rest;
        my $more  = $other->at;
        for my $from ( $sure .. $at->@* ) {
            for my $k ( 0 .. $more->$#* ) {
                my $n = $from + $k;
                $all[$n] = $n < @all ? $all[$n]->join( $more->[$k] ) : $rest->join( $more->[$k] );
            }
            for my $n ( $from + $more->@* .. $#all ) { $all[$n] = $all[$n]->join( $other->rest ) }
        }
        $after = $after->join( $other->rest );
        if ( !$rest->is_none ) {
            my $each = $other->each;
            $after = $after->join($each);
            for my $n ( $at->@* .. $#all ) { $all[$n] = $all[$n]->join($each) }
            $#all = $at->$#* if $#all > $at->$#*;
        }
        # (a value past the eighth position is one of the rest, and those before it are there)
        return __PACKAGE__->of( $sure + $other->sure, \@all, $after );
    }

    method first () { return $self->value(0) }
    method without_first () {
        return $self if $kind ne 'known' || !$at->@*;
        my @left = $at->@*;
        shift @left;
        return __PACKAGE__->of( $sure ? $sure - 1 : 0, \@left, $rest );
    }
    # last -> what pop gives: the last that is always there, one that may be absent, or one of the rest.
    method last () {
        my $all = $sure ? $rest->join( $at->[ $sure - 1 ] ) : $rest->join($UNDEF);
        for my $n ( $sure .. $at->$#* ) { $all = $all->join( $at->[$n] ) }
        return $all;
    }
    method without_last () {
        return $self if $kind ne 'known' || !$at->@*;
        my @left = $at->@*;
        pop @left if $rest->is_none;
        return __PACKAGE__->of( $sure ? $sure - 1 : 0, \@left, $rest );
    }

    # reaching($n) -> with an element at that index, made if it was not there, as were those before it.
    method reaching ($n) {
        return $self if $kind ne 'known' || $n < $sure;
        my @all = $at->@*;
        for my $k ( $sure .. $n ) { $all[$k] = $self->has($k)->join($UNDEF) }
        return __PACKAGE__->of( $n + 1, \@all, $rest );
    }
    # with($n, $type) -> with that written there.
    method with ( $n, $type ) {
        return $self if $kind ne 'known';
        my $made = $self->reaching($n);
        my @all  = $made->at->@*;
        $all[$n] = $type;
        return __PACKAGE__->of( $made->sure, \@all, $rest );
    }
    # touched($type) -> with that written to any of its elements.
    method touched ($type) {
        return $self if $kind ne 'known';
        my @all = map { $_->join($type) } $at->@*;
        return __PACKAGE__->of( $sure, \@all, $rest->is_none ? $rest : $rest->join($type) );
    }

    # tested($n, $type, $absent) -> with that at that index where it is there, and absent only if that may be so.
    method tested ( $n, $type, $absent ) {
        return $self if $kind ne 'known';
        my $all = $NO_LIST;
        if ( $absent && $self->may_lack($n) ) {
            my @before = $at->@*;
            $#before = $n - 1 if @before > $n;
            $all = __PACKAGE__->of( $sure, \@before, $n > @before ? $rest : $NONE );
        }
        return $all if $type->is_none;
        my @there = map { $self->has($_) } 0 .. $n - 1;
        push @there, $type;
        push @there, $at->[$_] for $n + 1 .. $at->$#*;
        return $all->join( __PACKAGE__->of( $n + 1 > $sure ? $n + 1 : $sure, \@there, $rest ) );
    }

    # text -> as CORE.tpm would write it.
    method text () {
        return $kind if $kind ne 'known';
        my @all;
        # (a position that may be absent, and is as those after the last, says no more than they do)
        my $last = $at->$#*;
        $last-- while $last >= $sure && $at->[$last] == $rest;
        for my $n ( 0 .. $last ) { push @all, $at->[$n]->text . ( $n < $sure ? '' : '?' ) }
        push @all, $rest->text . '...' if !$rest->is_none;
        return 'List[' . join( ', ', @all ) . ']';
    }
}

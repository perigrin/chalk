# ABOUTME: The Typed Perl grammar as rules on top of Perl's, and what a .tpm file declares: only
# ABOUTME: sub, multi sub, package and our, each a record (Chalk::Bootstrap::TypedPerl::Actions).
use 5.42.0;
use utf8;
use experimental 'class';
use Chalk::Grammar::Rule;
use Chalk::MOP::Type;

class Chalk::Grammar::TypedPerl {

    # extend($grammar, $added) -> $grammar with the rules of $added: a rule both
    # have gets $added's alternatives after its own. Neither is changed.
    sub extend ( $grammar, $added ) {
        my %more = map { $_->name => $_ } $added->@*;
        my @all  = map {
            my $rule = $_;
            my $more = delete $more{ $rule->name };
            $more
                ? Chalk::Grammar::Rule->new( name => $rule->name,
                    expressions => [ $rule->expressions->@*, $more->expressions->@* ] )
                : $rule;
        } $grammar->@*;
        return [ @all, grep { $more{ $_->name } } $added->@* ];
    }

    # declarations($context) -> what a parsed .tpm file declares, in order.
    # Any other statement is refused, and a sub with a body.
    sub declarations ($context) {
        die "a .tpm file does not parse\n" if !$context || $context->is_zero;
        my @declared;
        for my $item ( _statements($context) ) {
            my $made = _declaration($item);
            die 'a .tpm file holds declarations only: ' . ( $item->scanned_text =~ s/\A\s+|\n.*//gsr ) . "\n"
                if !$made || $made->{body};
            push @declared, $made;
        }
        return \@declared;
    }

    # The outermost statements of a file, first to last.
    sub _statements ($context) {
        my ( @found, @stack );
        push @stack, $context;
        while (@stack) {
            my $node = pop @stack;
            if ( ( $node->rule // '' ) eq 'StatementItem' ) { push @found, $node; next }
            push @stack, reverse $node->children->@*;
        }
        return @found;
    }

    # What a statement declares, or undef: the statement's own rule, not one inside it.
    my %DECLARES = map { $_ => true } qw(TypedSubroutine PackageDeclaration TypedOur);
    sub _declaration ($item) {
        my @stack = ($item);
        while (@stack) {
            my $node = pop @stack;
            my $rule = $node->rule // '';
            return $node->extract if $DECLARES{$rule};
            return undef if $rule ne '' && $rule ne 'StatementItem' && $rule ne 'CompoundStatement' && $rule ne '_';
            push @stack, reverse $node->children->@*;
        }
        return undef;
    }

    # type($type) -> the Chalk::MOP::Type a declared type is: what all its members
    # are below. That lattice has less in it: Inf and NaN are Nums there, a List
    # says nothing of its items, and Any is Unknown, as a FileHandle is.
    my %NAMED = ( Any => 'Unknown', FileHandle => 'Unknown', Inf => 'Num', NaN => 'Num' );
    sub type ($type) {
        my $all = Chalk::MOP::Type->named('None');
        for my $member ( $type->@* ) {
            my ( $name, $of ) = ref $member ? $member->@* : ($member);
            my $is = $name eq 'Maybe' ? type($of)->maybe
                : $name eq 'Optional' ? type($of)
                :                       Chalk::MOP::Type->named( $NAMED{$name} // $name );
            $all = $all->join($is);
        }
        return $all;
    }

    # returned_type(\@declarations) -> the name of the type that a sub of these declarations
    # returns: a List where one of them does (the one for list context), else the first's.
    sub returned_type ($declared) {
        my @types = map { type( $_->{returns} )->name } $declared->@*;
        return ( grep { $_ eq 'List' } @types ) ? 'List' : $types[0];
    }

    # fixity($declaration) -> 'infix', 'prefix' or 'postfix' of an operator, 'named' of any other sub.
    sub fixity ($declaration) {
        my ($of) = grep { $_ eq 'infix' || $_ eq 'prefix' || $_ eq 'postfix' } map { $_->{name} } $declaration->{attributes}->@*;
        return $of // 'named';
    }

    sub _attribute ( $declaration, $name ) {
        my ($of) = grep { $_->{name} eq $name } $declaration->{attributes}->@*;
        return $of ? $of->{value} // '' : undef;
    }

    # levels(\@declarations) -> the operators by precedence, tightest first: a list
    # of levels, each its operators { name, fixity, assoc }. The infix operators of a
    # class are one level, and so is one `:equiv` to another. `:tighter(OP)` and
    # `:looser(OP)` put a level right beside OP's. A file test is a named unary
    # (`:equiv(defined)`), whose place is not an operator's: it is in none.
    sub levels ($declarations) {
        my ( %at, %ops, @order );
        my $find = sub ($name) {
            for my $fixity (qw(infix prefix postfix)) { return $at{"$fixity $name"} if $at{"$fixity $name"} }
            return undef;
        };
        my %known = map { $_->{name} => true } grep { fixity($_) ne 'named' } $declarations->@*;
        my @todo  = grep { fixity($_) ne 'named' && $known{ _attribute( $_, 'equiv' ) // $_->{name} } } $declarations->@*;

        # each operator's level by number: its own, then one with its class's and its equiv's
        for my $op (@todo) {
            my $key = fixity($op) . " $op->{name}";
            my $assoc = _attribute( $op, 'assoc' );
            if ( $at{$key} ) {
                my $of = $ops{$key};
                $of->{assoc} = $assoc if !defined $of->{assoc};
                next;
            }
            push @order, $key;
            $at{$key}  = scalar @order;
            $ops{$key} = { name => $op->{name}, fixity => fixity($op), assoc => $assoc };
        }
        my $merge = sub ( $x, $y ) { $_ = $_ == $y ? $x : $_ for values %at };
        my %class;
        for my $op (@todo) {
            my ( $key, $class, $equiv ) = ( fixity($op) . " $op->{name}", _attribute( $op, 'infix' ), _attribute( $op, 'equiv' ) );
            if ( defined $class ) {
                my $first = $class{$class};
                if   ( defined $first ) { $merge->( $at{$first}, $at{$key} ) }
                else                    { $class{$class} = $key }
            }
            $merge->( $find->($equiv), $at{$key} ) if defined $equiv;
        }
        my ( %level, @levels );
        for my $key (@order) {
            push @levels, $level{ $at{$key} } = { ops => [] } unless $level{ $at{$key} };
            push $level{ $at{$key} }{ops}->@*, $ops{$key};
        }

        # each level's place: beside the one its relation names
        for my $op (@todo) {
            my $level = $level{ $at{ fixity($op) . " $op->{name}" } };
            for my $side (qw(tighter looser)) {
                my $other = _attribute( $op, $side ) // next;
                my $of = $find->($other) // die "the precedence of $op->{name} (" . fixity($op) . "): no operator $other\n";
                $level->{beside} = [ $side, $level{$of} ];
            }
        }
        my @placed = grep { !$_->{beside} } @levels;
        die 'the levels of ' . join( ' and ', map { $_->{ops}[0]{name} } @placed ) . " have no order between them\n" if @placed != 1;
        my @rest = grep { $_->{beside} } @levels;
        while (@rest) {
            my @later;
            for my $level (@rest) {
                my ( $side, $other ) = $level->{beside}->@*;
                my ($i) = grep { $placed[$_] == $other } 0 .. $#placed;
                if ( !defined $i ) { push @later, $level; next }
                splice @placed, $side eq 'tighter' ? $i : $i + 1, 0, $level;
            }
            die 'the levels of ' . join( ' and ', map { $_->{ops}[0]{name} } @later ) . " have no order between them\n" if @later == @rest;
            @rest = @later;
        }

        # an operator that states no associativity has its level's
        my @all;
        for my $level (@placed) {
            my ($assoc) = grep { defined } map { $_->{assoc} } $level->{ops}->@*;
            push @all, [ map { { $_->%*, assoc => $_->{assoc} // $assoc } } $level->{ops}->@* ];
        }
        return \@all;
    }
}

1;

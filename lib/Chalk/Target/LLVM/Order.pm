# ABOUTME: A program's T1 nodes in the order they are lowered, as blocks: operands first, what is pinned
# ABOUTME: where it runs, the rest where Schedule.pm places it. Refuses what no family lowers.
use 5.42.0;
use utf8;
use experimental 'class';

use Chalk::IR::Graph                  ();
use Chalk::IR::Loader                 ();
use Chalk::Target::LLVM::Choices      ();
use Chalk::Target::LLVM::Order::Block ();
use Chalk::Target::LLVM::Schedule     ();

# A POINT is a control node: what is pinned, and where control starts, forks, joins and ends.
# With no loops (refused), the points can be put in one order, each after all that lead to it.
class Chalk::Target::LLVM::Order {
    field $ret :param;            # the program's Return
    field $ops :param;            # { T1 operation that some family lowers => true }
    field @blocks :reader;        # the entry first, each after all that go to it
    field %block;                 # refaddr of a point -> its block

    my $NUMERIC = qr/\A(?:Add|Subtract|Multiply|Divide|Modulo|Num\w+)\z/;
    my $NO_CODE = qr/\A(?:Start|MemStart|Return|If|Proj|Region|Phi|PackageMark)\z/;
    my $CHOICE  = qr/\A(?:TernaryExpr|DefinedOr|And|Or)\z/;
    my $MAY_DIE = qr/\A(?:Divide|Modulo|Negate|Repeat)\z/;    # (or, of a huge count, run out of memory)
    my %CONTROL = ( Loop => 'a loop', Exc => 'an eval or a try, which may catch a die', Unwind => 'a die' );

    ADJUST {
        for my $phase (@Chalk::IR::Loader::PHASE_GRAPHS) { $self->_refuse("a $phase->[0] block") }
        my @nodes = Chalk::IR::Graph::own_nodes($ret);
        # (looked for everywhere, as no value may lead to one)
        for my $node (@nodes) {
            $self->_refuse( $CONTROL{ $node->operation } ) if $CONTROL{ $node->operation };
            $self->_refuse('`local`') if $node->operation eq 'EntryWrite' && $node->local;
            $self->_refuse('an eval') if $node->operation eq 'Region' && blessed( $node->eval_entry );
        }
        my %used;
        for my $node ( $self->_reached( $self->_points ) ) {
            my $op = $node->operation;
            $self->_refuse("the operation $op") unless $ops->{$op} || $op =~ $NO_CODE || $op =~ $CHOICE;
            $used{ refaddr($node) } = true;
        }
        # (perl runs it, and it may die there: nothing in the graph says where)
        for my $node (@nodes) {
            $self->_refuse( 'a ' . $node->operation . ' whose value nothing uses' ) if $node->operation =~ /\A(?:Divide|Modulo)\z/ && !$used{ refaddr($node) };
        }
        # A CHOICE BECOMES A BRANCH: from here on the graph is another one.
        my @branched = Chalk::Target::LLVM::Choices->new( nodes => \@nodes )->branched;
        $self->_build( Chalk::Target::LLVM::Schedule->new( nodes => \@branched ) );
    }

    # nodes() -> the nodes of all blocks, merges too.
    method nodes () { return map { ( $_->phis, $_->nodes ) } @blocks }

    # way($phi, $block) -> the value $phi has when control comes from $block.
    method way ( $phi, $from ) {
        my @ends = $phi->region->inputs->@*;
        my ($i)  = grep { refaddr( $block{ refaddr( $ends[$_] ) } ) == refaddr($from) } 0 .. $#ends;
        return $phi->inputs->[$i];
    }

    # operands($node) -> the T1 nodes whose values it reads. A numeric op makes its own numbers,
    # so it reads through a coercion to one.
    method operands ($node) {
        my $op = $node->operation;
        return () if $op eq 'Proj' || $op eq 'Region';
        # (a store's target is a place, not a value)
        return $node->inputs->[1] if $op eq 'If' || $op eq 'EntryWrite';
        return $node->inputs->@* unless $op =~ $NUMERIC;
        my @operands;
        for my $input ( $node->inputs->@* ) {
            my $operand = $input;
            $operand = $operand->inputs->[0] while $operand->operation eq 'Coerce' && $operand->stamp_is(qw(Int Num));    # static type
            push @operands, $operand;
        }
        return @operands;
    }

    method _build ($schedule) {
        my @points  = $self->_points;
        my @reached = $self->_reached(@points);
        my %point   = map { ( refaddr($_) => true ) } @points;
        my %known   = map { ( refaddr($_) => true ) } @reached;
        for my $problem ( $schedule->problems ) {
            my ( $node, $why ) = @$problem;
            $self->_refuse( 'a ' . $node->operation . " with no one place: $why" ) if $known{ refaddr($node) };
        }
        my ( %phis, %after );    # refaddr of a point -> the merges there; what else is lowered just after it
        for my $node (@reached) {
            my $op = $node->operation;
            $self->_refuse("a $op that is no branch") if $op =~ $CHOICE;
            push $phis{ refaddr( $node->region ) }->@*, $node if $op eq 'Phi';
            next if $op =~ $NO_CODE || $point{ refaddr($node) };
            my $place = $schedule->place($node);
            $self->_refuse("a $op with no place") unless $place && $point{ refaddr($place) };
            push $after{ refaddr($place) }->@*, $node;
        }
        # Last block first: a block is made with those it goes to.
        my @run;                 # the points of one block
        for my $point ( reverse @points ) {
            unshift @run, $point;
            next unless $point->operation =~ /\A(?:Start|Proj|Region)\z/;
            my $last  = $run[-1];
            my @next  = map { $block{ refaddr($_) } } $self->_next($last);
            my @nodes = map { ( ( $_->operation =~ $NO_CODE ? () : $_ ), ( $after{ refaddr($_) } // [] )->@* ) } @run;
            my $made  = Chalk::Target::LLVM::Order::Block->new(
                phis  => $phis{ refaddr($point) } // [],
                nodes => \@nodes,
                test  => $last->operation eq 'If' ? $last->inputs->[1] : undef,
                next  => \@next,
            );
            for my $its (@run) { $block{ refaddr($its) } = $made }
            unshift @blocks, $made;
            @run = ();
        }
        $self->_refuse_early(@reached);
    }

    # WHAT MAY DIE runs only where perl runs it. T1 has one node for a value however often it is
    # written, and its place is above all its uses: with one in each of two arms, above both, where
    # perl may run neither. So every way on from its place must come to a use of it.
    method _refuse_early (@reached) {
        my ( %in, %wanted );    # refaddr of a node -> the block it runs in; the blocks it is wanted in
        for my $its (@blocks) {
            for my $node ( $its->nodes ) { $in{ refaddr($node) } = refaddr($its) }
            for my $next ( $its->next ) {
                for my $phi ( $next->phis ) { $wanted{ refaddr( $self->way( $phi, $its ) ) }{ refaddr($its) } = true }
            }
        }
        # Users first. One that is itself wanted only further down wants nothing here.
        for my $node ( reverse @reached ) {
            next if $node->operation eq 'Phi';
            my $its    = $block{ refaddr($node) };
            my $where  = $its ? refaddr($its) : $in{ refaddr($node) };
            my $wanted = $its || $self->_on_every_way( $where, $wanted{ refaddr($node) } );
            $self->_refuse( 'a ' . $node->operation . ' wanted only on some ways from its place' ) if !$wanted && $node->operation =~ $MAY_DIE;
            next unless $wanted;
            for my $operand ( $self->operands($node) ) { $wanted{ refaddr($operand) }{$where} = true }
        }
    }

    # _on_every_way($where, $in) -> does every way on from the block $where come to one of $in?
    # (both by refaddr)
    method _on_every_way ( $where, $in ) {
        my %comes;
        for my $its ( reverse @blocks ) {
            my @next = $its->next;
            my $does = $in->{ refaddr($its) } || @next && !grep { !$comes{ refaddr($_) } } @next;
            $comes{ refaddr($its) } = $does;
        }
        return $comes{$where};
    }

    # _reached(@points) -> the nodes whose values they need, themselves too, operands first.
    method _reached (@points) {
        my ( %listed, @reached );
        for my $point (@points) {
            my @todo = ($point);
            while (@todo) {
                my $node = $todo[-1];
                if ( $listed{ refaddr($node) } ) { pop @todo; next }
                if ( my @first = grep { !$listed{ refaddr($_) } } $self->operands($node) ) {
                    push @todo, reverse @first;
                    next;
                }
                $listed{ refaddr($node) } = true;
                push @reached, $node;
                pop @todo;
            }
        }
        return @reached;
    }

    # _points() -> every point that leads to the Return, Start first, each after all that lead to it.
    method _points () {
        my %seen = ( refaddr($ret) => true );
        my @todo = ($ret);
        my ( %waits, $start );
        while ( my $point = shift @todo ) {
            my $op = $point->operation;
            if ( $op eq 'Start' ) { $start = $point; next }
            my @before = grep { blessed($_) } $self->_before($point);
            $self->_refuse("a $op that no control leads to") unless @before;
            $waits{ refaddr($point) } = @before;
            push @todo, grep { !$seen{ refaddr($_) }++ } @before;
        }
        my @ready = ($start);
        my @points;
        while ( my $point = pop @ready ) {
            push @points, $point;
            my @next = $self->_next($point);
            for my $next (@next) {
                $self->_refuse( 'a ' . $next->operation . ' that control does not come back from' ) unless $waits{ refaddr($next) };
            }
            push @ready, grep { !--$waits{ refaddr($_) } } reverse @next;
        }
        return @points;
    }

    # _before($point) -> the points control comes to it from.
    method _before ($point) {
        return $point->inputs->@*   if $point->operation eq 'Region';
        return $point->inputs->[0] if $point->operation eq 'Proj';
        return $point->control_in;
    }

    # _next($point) -> the points control goes to from it: two for an If, where it holds first.
    method _next ($point) {
        my $op = $point->operation;
        return () if $op eq 'Return';
        if ( $op eq 'If' ) {
            my @ways = sort { $a->index <=> $b->index } grep { $_->operation eq 'Proj' } $point->successors_by_input;
            $self->_refuse( 'an If with ' . @ways . ' ways' ) unless @ways == 2;
            return @ways;
        }
        # (another Return there is not this program's: a graph built over an earlier one)
        my @next = grep { $_->operation ne 'Return' || refaddr($_) == refaddr($ret) } $point->successors;
        push @next, grep { $_->operation eq 'Region' } $point->successors_by_input;
        $self->_refuse( "a $op with " . @next . ' successors' ) if @next != 1;
        return @next;
    }

    method _refuse ($why) { die "T2: out of its slices ($why)\n" }
}

1;

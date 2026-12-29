# ABOUTME: Perl operator precedence table for the Precedence semiring.
# ABOUTME: Returns array of {assoc, ops} hashes, lower index = higher precedence.
use 5.42.0;
use utf8;
use experimental 'class';
use Chalk::Grammar::Perl::CoreTable;

class Chalk::Grammar::Perl::PrecedenceTable {
    # Returns the operator precedence table.
    # Each entry: { assoc => 'left'|'right'|'nonassoc'|'chained', ops => [...] }
    # Lower index = higher precedence (tighter binding).
    # The levels are CORE.tpm's (CoreTable), from `**` to `..`, and the low words.
    #
    # WHERE THE PARSER DIFFERS from CORE.tpm, which is perl's:
    #   isa   is on `<`'s level there: `1 < $x isa C` is a syntax error. It has
    #         a level of its own here, tighter, and the parser reads it.
    #   ==    chains with != eq ne there. Here none of its level does: a chain is
    #         refused.
    sub get_table() {
        my ( @table, $started );
        for my $level ( Chalk::Grammar::Perl::CoreTable::levels()->@* ) {
            my ( @ops, %is, $assoc );
            for my $op ( $level->@* ) {
                next if $op->{fixity} ne 'infix';
                $is{ $op->{name} } = true;
                $assoc //= $op->{assoc};
                push @ops, $op->{name} if $op->{name} ne 'isa';
            }
            $started = true if $is{'**'};
            next if !$started || !@ops || $is{'='} || $is{','};
            push @table, { assoc => 'nonassoc', ops => ['isa'] } if $is{isa};
            my %entry = ( assoc => $assoc eq 'chain_na' ? 'nonassoc' : $assoc, ops => \@ops );
            $entry{level} = low_word_level()     if $is{and};
            $entry{level} = low_word_level() + 1 if $is{or};
            push @table, \%entry;
        }
        return @table;
    }

    # perlop L24, L25: `and`, then `or xor` -- looser than ?: (Chalk level
    # 100), assignment (101), the comma and the rightward list operators.
    # An entry's `level` puts it there; the others' level is their index.
    # `$x = $a or $b` is ($x = $a) or $b; `print 0 or die` is
    # (print 0) or die. low_word_level is the loosest level a comma-list
    # item or a list operator's bare argument may not reach.
    sub low_word_level() { return 103; }

    # perlop L22, the rightward list operators (`push @a, LIST`, `print
    # LIST` written without parens): looser than assignment (101) and the
    # comma, tighter than not/and/or. A bare list operator's list runs to
    # the end of what is tighter than this.
    sub list_op_level() { return 102.5; }

    # Build a lookup hash: operator_string => { level => N, assoc => str }
    # Cached as package variable for efficiency.
    my %op_lookup;
    my $lookup_built = false;

    sub _build_lookup() {
        return if $lookup_built;
        my @table = get_table();
        my $last = scalar(@table) - 1;
        for my $i (0 .. $last) {
            for my $op ($table[$i]->{ops}->@*) {
                $op_lookup{$op} = { level => $table[$i]->{level} // $i,
                                    assoc => $table[$i]->{assoc} };
            }
        }
        $lookup_built = true;
    }

    # Look up an operator. Returns { level => N, assoc => str } or undef.
    sub lookup($op) {
        _build_lookup();
        return $op_lookup{$op};
    }

    # Named-unary operators at perlop L10.
    # These sit between binary-op levels (0-14) and assignment (100).
    # Source: perlop "Named Unary Operators" + PREFIX_BUILTINS cross-check.
    my @NAMED_UNARY = qw(
        defined exists ref scalar length chr ord
        keys values each delete substr sprintf join split
        abs int hex oct sqrt sin cos exp log
        lc uc lcfirst ucfirst quotemeta
        fileno tell wantarray caller
    );

    # perlop L10 (named-unary) sits between Chalk binary-op level 4 (<< >>)
    # and level 5 (isa). No integer slot exists between 4 and 5, so 4.5 is
    # used. Perl's numeric comparison handles fractional values natively.
    # The principled long-term fix is to renumber the entire table to leave
    # an integer gap (Option A in step2-second-blocker.md); 4.5 unblocks
    # Step 2 without requiring a table-wide renumber.
    sub named_unary_level() { return 4.5; }

    # perlop L23 (not) sits between Chalk binary-op level 12 (.. ...) and
    # `and` (103). It is not placed below ?: and assignment as perlop has it:
    # the level check would then refuse `my $x = not $y`, where a prefix
    # `not` on the right is perl's. It is tighter than `and` and `or`/`xor`,
    # looser than every binary operator through level 12.
    sub not_level() { return 12.5; }

    # Named unary operators do not chain: `defined defined $x` is a syntax
    # error in Perl, so the associativity is 'nonassoc'.
    sub named_unary_assoc() { return 'nonassoc'; }

    my %_named_unary_lookup;
    my $_named_unary_built = false;

    sub _build_named_unary_lookup() {
        return if $_named_unary_built;
        $_named_unary_lookup{$_} = 1 for @NAMED_UNARY;
        $_named_unary_built = true;
    }

    # Returns true if $name is a named-unary operator.
    sub is_named_unary($name) {
        _build_named_unary_lookup();
        return exists $_named_unary_lookup{$name};
    }
}

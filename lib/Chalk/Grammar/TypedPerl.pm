# ABOUTME: The Typed Perl grammar as rules on top of Perl's, and what a .tpm file declares: only
# ABOUTME: sub, multi sub, package and our, each a record (Chalk::Bootstrap::TypedPerl::Actions).
use 5.42.0;
use utf8;
use experimental 'class';
use Chalk::Grammar::Rule;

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
}

1;

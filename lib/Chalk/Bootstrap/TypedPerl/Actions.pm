# ABOUTME: Semantic actions for the Typed Perl grammar (docs/chalk-typed-perl.bnf): types and the
# ABOUTME: declarations that carry them, as plain records. Perl's own rules keep Perl::Actions'.
use 5.42.0;
use utf8;
use experimental 'class';

use Chalk::Bootstrap::Perl::Actions;

# A type is the list of its members, each a name or [name, type in its
# brackets]: `Num|List[Str]` is ['Num', ['List', ['Str']]].
#
# A declaration is { kind => 'package' | 'our' | 'sub', name => ... }; an `our`
# has a `type`, a sub:
#   multi       is it one of several of its name
#   attributes  [{ name, value }], value undef without brackets
#   params      [{ name, type, default, attributes, invocant }], undef without a
#               signature; `name` as written (`\@array`), `default` its source
#   returns     a type, undef without one
#   body        has it one
class Chalk::Bootstrap::TypedPerl::Actions :isa(Chalk::Bootstrap::Perl::Actions) {

    # The focused leaves below $ctx, by the rule that made each: { RULE => [values] }.
    my sub _by_rule ($ctx) {
        my %of;
        push $of{ $_->rule // '' }->@*, $_->extract for $ctx->leaves;
        return \%of;
    }

    my sub _text ($ctx) { return $ctx->scanned_text =~ s/\A\s+|\s+\z//gr }

    method DeclaredWord ($ctx)  { return { word => _text($ctx) } }
    method OperatorName ($ctx)  { return { word => _text($ctx) } }
    method TypedVariable ($ctx) { return { variable => _text($ctx) } }

    method SubName ($ctx) {
        my $of = _by_rule($ctx);
        return ( $of->{DeclaredWord} // $of->{OperatorName} )->[0];
    }

    method SubKeyword ($ctx)   { return { multi => _text($ctx) =~ /\Amulti/ ? true : false } }
    method MultiKeyword ($ctx) { return { multi => true } }

    method TypeTerm ($ctx) {
        my $of   = _by_rule($ctx);
        my $name = $of->{DeclaredWord}[0]{word};
        return { term => $of->{TypeExpression} ? [ $name, $of->{TypeExpression}[0] ] : $name };
    }

    method TypeExpression ($ctx) {
        my $of = _by_rule($ctx);
        return [ ( $of->{TypeExpression} // [ [] ] )->[0]->@*, $of->{TypeTerm}[0]{term} ];
    }

    # (its argument is its text: a name, `<<`, `\[$@%]`)
    method Attribute ($ctx) {
        my ( $name, $value ) = _text($ctx) =~ /\A:\s*([\w:]+)\s*(?:\((.*)\))?\z/s;
        return { name => $name, value => $value };
    }

    method TypedParam ($ctx) {
        my $of        = _by_rule($ctx);
        my $variable  = $of->{TypedVariable}[0]{variable};
        my ($default) = map { _text($_) } grep { ( $_->rule // '' ) eq 'Expression' } $ctx->leaves;
        # `\(@list)`, by reference, with its default inside
        my $by_ref = grep { !ref && /\A\\\(/ } ( $of->{''} // [] )->@*;
        return { param => {
            name       => $by_ref ? "\\$variable" : $variable,
            type       => $of->{TypeExpression}[0],
            default    => $default,
            attributes => ( $of->{AttributeList} // [ [] ] )->[0],
            invocant   => false,
        } };
    }

    # A parameter of Perl's own signature, beside ones that have types.
    my sub _untyped ($constant) {
        return { name => $constant->value, type => undef, default => undef, attributes => [], invocant => false };
    }

    # The parameters below $ctx, in order.
    my sub _params ($ctx) {
        my @params;
        for my $leaf ( $ctx->leaves ) {
            my ( $rule, $value ) = ( $leaf->rule // '', $leaf->extract );
            if    ( $rule eq 'TypedParam' )      { push @params, $value->{param} }
            elsif ( $rule eq 'TypedParams' )     { push @params, $value->{params}->@* }
            elsif ( $rule eq 'Invocant' )        { push @params, { $value->{params}[0]->%*, invocant => true } }
            elsif ( $rule eq 'SignatureParam' )  { push @params, _untyped($value) }
            elsif ( $rule eq 'SignatureParams' ) { push @params, map { _untyped($_) } $value->@* }
        }
        return { params => \@params };
    }

    method Invocant ($ctx)       { return _params($ctx) }
    method TypedParams ($ctx)    { return _params($ctx) }
    method TypedSignature ($ctx) { return _params($ctx) }

    method TypedSubSignature ($ctx) {
        my $of = _by_rule($ctx);
        return $of->{TypedSignature}[0] if $of->{TypedSignature};
        return { params => [ map { _untyped($_) } $of->{Signature}[0]->@* ] };
    }

    method TypedSubHead ($ctx) { return _head( _by_rule($ctx) ) }

    sub _head ($of) {
        return {
            name       => ( $of->{SubName} // $of->{OperatorName} // $of->{DeclaredWord} )->[0]{word},
            multi      => ( $of->{SubKeyword} // $of->{MultiKeyword} )->[0]{multi},
            attributes => ( $of->{AttributeList} // [ [] ] )->[0],
        };
    }

    method TypedSubroutine ($ctx) {
        my $of        = _by_rule($ctx);
        my $signature = ( $of->{TypedSubSignature} // $of->{TypedSignature} // [] )->[0];
        $signature //= { params => [ map { _untyped($_) } $of->{Signature}[0]->@* ] } if $of->{Signature};
        return {
            kind => 'sub',
            ( $of->{TypedSubHead} ? $of->{TypedSubHead}[0] : _head($of) )->%*,
            params  => $signature ? $signature->{params} : undef,
            returns => ( $of->{TypeExpression} // [] )->[0],
            body    => $of->{Block} ? true : false,
        };
    }

    method PackageDeclaration ($ctx) {
        return { kind => 'package', name => _by_rule($ctx)->{DeclaredWord}[0]{word} };
    }

    method TypedOur ($ctx) {
        my $of = _by_rule($ctx);
        return { kind => 'our', name => $of->{TypedVariable}[0]{variable}, type => $of->{TypeExpression}[0] };
    }

    method GlobVariable ($ctx) {
        return $ctx->factory->make( 'Constant', const_type => 'variable', value => _text($ctx) );
    }

    # Perl's @{ EXPR } and %{ EXPR }, and ${ EXPR }.
    method CircumfixDeref ($ctx) {
        my ($sigil)  = _text($ctx) =~ /\A([\$\@%])/;
        my ($target) = grep { $_ isa Chalk::IR::Node } map { $_->extract } $ctx->leaves;
        return undef unless defined $target;
        my $sigil_node = $ctx->factory->make( 'Constant', const_type => 'string', value => $sigil );
        return $ctx->factory->make( 'PostfixDeref', sigil => $sigil, inputs => [ $target, $sigil_node ] );
    }
}

1;

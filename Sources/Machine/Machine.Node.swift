public import Graph
import Ordinal
public import Tagged

extension Machine {

    @safe
    public enum Node<Leaf, Failure: Swift::Error, Mode> {

        case leaf(Leaf)

        case pure(Value<Mode>)

        case map(child: ID, transform: Transform.Erased<Mode>)

        case tryMap(child: ID, transform: Transform.Throwing<Mode, Failure>)

        case flatMap(child: ID, next: Next.Erased<Mode, ID>)

        case sequence(a: ID, b: ID, combine: Combine.Erased<Mode>)

        case oneOf([ID])

        case many(child: ID, finalize: Finalize.Array<Mode>)

        case fold(child: ID, initial: Value<Mode>, combine: Combine.Erased<Mode>)

        case optional(child: ID, wrapSome: Transform.Erased<Mode>, noneValue: Value<Mode>)

        case ref(ID)

        case hole
    }
}

extension Machine.Node: Sendable
where Leaf: Sendable, Failure: Sendable, Mode: Sendable {}

extension Machine.Node {

    public typealias ID = Graph.Node<Self>
}

extension Machine.Node {

}

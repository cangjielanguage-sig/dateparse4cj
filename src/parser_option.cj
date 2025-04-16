package dateparse

/**
 * ParserOption 接口定义了解析器选项的行为
 * 所有用于配置 Parser 行为的选项都需要实现这个接口
 */
public interface ParserOption {
    /**
     * 将选项应用到解析器上
     * @param parser 要配置的解析器实例
     */
    func apply(parser: Parser): Unit
}
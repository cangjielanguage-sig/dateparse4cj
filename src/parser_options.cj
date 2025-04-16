package dateparse

/**
 * ParserOptions 提供各种解析选项的静态工厂方法
 * 通过这个类可以方便地创建各种配置解析器行为的选项
 */
public class ParserOptions{
    /**
     * 创建设置是否优先将第一个数字解析为月份的选项
     * @param preferMonthFirst 如果为 true，则优先将第一个数字解析为月份；否则优先解析为日期
     * @return 配置月份优先的解析选项
     */
    public static func preferMonthFirst(preferMonthFirst: Bool): ParserOption{
        return PreferMonthFirstOption(preferMonthFirst)
    }

    /**
     * 创建设置是否在月份解析出错时尝试交换日期和月份的选项
     * @param retryAmbiguousDateWithSwap 如果为 true，则在月份超出范围时尝试交换日期和月份
     * @return 配置交换重试的解析选项
     */
    public static func retryAmbiguousDateWithSwap(retryAmbiguousDateWithSwap: Bool): ParserOption{
        return RetryAmbiguousDateWithSwapOption(retryAmbiguousDateWithSwap)
    }
}

/**
 * 月份优先选项的具体实现
 * 决定在解析日期字符串时是否优先将第一个数字识别为月份
 */
class PreferMonthFirstOption <: ParserOption{
    private let preferMonthFirst: Bool
    init(preferMonthFirst: Bool) {
        this.preferMonthFirst = preferMonthFirst
    }
    public func apply(parser: Parser){
        parser.setPreferMonthFirst(this.preferMonthFirst)
    }
}

/**
 * 交换日期月份重试选项的具体实现
 * 决定在解析出错时是否尝试交换日期和月份并重新解析
 */
class RetryAmbiguousDateWithSwapOption <:ParserOption{
    private let retryAmbiguousDateWithSwap: Bool
    init(retryAmbiguousDateWithSwap: Bool) {
        this.retryAmbiguousDateWithSwap = retryAmbiguousDateWithSwap
    }
    public func apply(parser: Parser){
        parser.setRetryAmbiguousDateWithSwap(this.retryAmbiguousDateWithSwap)
    }
}
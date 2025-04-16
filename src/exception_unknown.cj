package dateparse

/**
 * ExceptionUnknown 异常表示无法识别的日期格式
 * 当解析器无法确定日期字符串的格式时抛出此异常
 */
class ExceptionUnknown <: Exception{
    /**
     * 创建一个新的未知格式异常
     * @param message 无法解析的日期字符串
     */
    public init(message: String) {
        super("Could not find format for " + message)
    }
}
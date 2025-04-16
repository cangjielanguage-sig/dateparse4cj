package dateparse

/**
 * ExceptionAmbiguous 异常表示日期格式存在歧义
 * 当日期格式中月份和日期的顺序不明确时抛出此异常
 * 例如，在严格解析模式下，04/02/2014 这样的日期无法确定是 MM/DD/YYYY 还是 DD/MM/YYYY
 */
class ExceptionAmbiguous <: Exception{
    /**
     * 创建一个新的日期格式歧义异常
     * 初始化时设置标准错误信息
     */
    public init() {
        super("This date has ambiguous mm/dd vs dd/mm type format")
    }
}
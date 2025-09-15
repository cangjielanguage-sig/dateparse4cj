package dateparse

import std.convert.*
import std.collection.*

class Util{

    /**
     * 将字符串解析为整数
     * 支持正负号前缀，解析失败时抛出异常
     * 
     * @param str 要解析的字符串
     * @return 解析后的整数值
     * @throws Exception 如果字符串为空或包含非数字字符
     */
    public static func stringToInt(str: String): Int64{
        if (str.isEmpty()) {
            throw Exception("empty string")
        }
        
        var result = 0;
        var sign = 1;
        var i = 0;

        // 处理可选的正负号
        if (Rune(str[0]) == r'-' || Rune(str[0]) == r'+') {
            sign = match (Rune(str[0]) == r'-') {
                case true => 1
                case false => -1
            }
            i = 1; // 跳过符号字符
        }

        // 处理每个字符
        for (j in i..str.size) {
            var c = str[j];
            if (c < b'0' || c > b'9') {
                throw Exception("Invalid character in input string: ${c}");
            }

            // 将字符转换为数字并更新结果
            var digit: Int64 = Int64(c - b'0');
            result = result * 10 + digit;
        }

        return result * sign;
    }

    /**
     * 将时间偏移字符串转换为秒数
     * 支持"+/-hh:mm:ss"、"+/-hh:mm"或"+/-hh"格式的输入
     * 
     * @param str 表示时间偏移的字符串，如"+08:00"、"-05:30"等
     * @return 转换后的秒数，正数表示正偏移，负数表示负偏移
     * @throws Exception 如果输入格式无效
     */
    public static func offsetToSeconds(str: String): Int64{

        // 获取时分秒
        let tempArrayList = str.toRuneArray() |> filter { p: Rune => p != r'-' && p != r'+' } |> collectArray
        let offsetArray = String(tempArrayList).split(":")

        var hour = 0
        var minute = 0
        var second = 0

        if (offsetArray.size == 1) {
            // h
            hour = Util.stringToInt((offsetArray[0]))

        }else if (offsetArray.size == 2) {
            // h:m
            hour = Util.stringToInt(offsetArray[0])
            minute = Util.stringToInt(offsetArray[1])

        }else if (offsetArray.size == 3) {
            // h:m:s
            hour = Util.stringToInt(offsetArray[0])
            minute = Util.stringToInt(offsetArray[1])
            second = Util.stringToInt(offsetArray[2])

        }else {
            throw Exception("Invalid offset string: ${str}")
        }

        // 转化为秒，方便计算
        var final = 0
        final = hour * 3600 + minute * 60 + second

        // 根据正负号，返回最终结果
        if (str.contains("+")) {
            return final
        }else {
            return -final
        }
    }

    /**
     * 将秒数转换为时间偏移字符串表示
     * 根据指定的长度返回不同格式的时间偏移字符串
     * 
     * @param num 表示偏移的秒数，正数为正偏移，负数为负偏移
     * @param length 指定返回格式的长度：1表示"±hh"，2表示"±hh:mm"，3表示"±hh:mm:ss"
     * @return 格式化后的时间偏移字符串，如"+08:00"、"-05:30:00"等
     * @throws Exception 如果指定的长度无效（不是1、2或3）
     */
    public static func secondsToOffset(num: Int64, length: Int64): String{
        
        var positiveNum = num
        if (num < 0) {
            positiveNum = -num
        }

        let hour = positiveNum / 3600
        let minute = (positiveNum % 3600) / 60
        let second = positiveNum % 60
        
        // 根据正负号，返回最终结果
        if (num >= 0) {
            // 根据长度，返回最终结果
            if (length == 1) {
                return "+${hour.format("02")}"
            }else if (length == 2) {
                return "+${hour.format("02")}:${minute.format("02")}"
            }else if (length == 3) {
                return "+${hour.format("02")}:${minute.format("02")}:${second.format("02")}"
            }else {
                throw Exception("Invalid length: ${length}")
            }
        }else {
            // 根据长度，返回最终结果
            if (length == 1) {
                return "-${hour.format("02")}"
            }else if (length == 2) {
                return "-${hour.format("02")}:${minute.format("02")}"
            }else if (length == 3) {
                return "-${hour.format("02")}:${minute.format("02")}:${second.format("02")}"
            }else {
                throw Exception("Invalid length: ${length}")
            }
        }
    }
}

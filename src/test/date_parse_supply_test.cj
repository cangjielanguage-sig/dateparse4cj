package dateparse.test

import std.unittest.*
import std.unittest.testmacro.*
import std.collection.HashMap
import std.time.*
import dateparse.*

@Test
class DateParseSupplyTest{

    // 补充时间格式测试1
    @TestCase
    public func testSupplyFormat(): Unit{
        
        let supplyInput1 = HashMap<String, String>([
            // 微秒级精度格式
            ("2024-03-28T15:30:45.123456789 +08:00","2024-03-28T15:30:45.123456789+08:00"),
            // 完整月份+星期组合格式
            ("March 28, 2025 (Friday)","2025-03-28T00:00:00+08:00"),
            // ANSI C asctime()样式
            ("Fri Mar 28 15:30:45 2025","2025-03-28T15:30:45+08:00")
        ])

        let opt = ParserOptions.retryAmbiguousDateWithSwap(true)
        for (item in supplyInput1){
            var ts: DateTime = DateParse.default.parseAny(item[0], None, [opt])
            @Expect(ts.toString(), item[1])
        }
    }
}



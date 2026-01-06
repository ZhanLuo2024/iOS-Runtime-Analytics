//
//  DggAnalyticsDataBase.m
//  DggStatisticsSDK
//
//  Created by cass的能源诊断系统 on 2021/10/15.
//

#import "DggAnalyticsDataBase.h"

/**
 DatabaseName
*/
static NSString * const DggAnalyticsDefaultDatabaseName = @"dggAnalyticsDatabase.sqlite";

@interface DggAnalyticsDataBase ()

@property (nonatomic, copy) NSString * filePath;

/**
 dispatch queue
 */
@property (nonatomic, strong) dispatch_queue_t queue;


@end

@implementation DggAnalyticsDataBase {
    sqlite3 *_database;
}

- (instancetype)init {
    return [self initWithFilePath:nil];
}

- (instancetype)initWithFilePath:(nullable NSString *)filePath {
    self = [super init];
    if (self) {
        _filePath = filePath ?: [NSSearchPathForDirectoriesInDomains(NSCachesDirectory, NSUserDomainMask, YES).lastObject stringByAppendingPathComponent:DggAnalyticsDefaultDatabaseName];
        
        //init queue
        NSString *label = [NSString stringWithFormat:@"cn.dggdata.queue.%p", self];
        _queue = dispatch_queue_create([label UTF8String], DISPATCH_QUEUE_SERIAL);
        
        //open database
        [self open];
        
        [self queryLocalDatabaseEventCount];
    }
    return self;
}

- (void)open {
    dispatch_async(self.queue, ^{
        //init SQLite
        if (sqlite3_initialize() != SQLITE_OK) {
            return;
        }
        
        //open database
        if (sqlite3_open_v2([self.filePath UTF8String], &(self->_database), SQLITE_OPEN_READWRITE | SQLITE_OPEN_CREATE, NULL) != SQLITE_OK) {
            return NSLog(@"SQLite stmt prepare error: %s", sqlite3_errmsg(self.database));
        }
        
        char *error;
        // creat database
        NSString *sql = @"CREATE TABLE IF NOT EXISTS events (id INTEGER PRIMARY KEY AUTOINCREMENT, event BLOB);";
        
        // creat table
        if (sqlite3_exec(self.database, [sql UTF8String], NULL, NULL, &error) != SQLITE_OK) {
            return NSLog(@"Create events Failure %s", error);
        }
    });
}

static sqlite3_stmt *insertStmt = NULL;
- (void)insertEvent:(NSDictionary *)event {
    dispatch_async(self.queue, ^{
        if (insertStmt) {
            sqlite3_reset(insertStmt);
        } else {
            // insert sql
            NSString *sql = @"INSERT INTO events (event) values (?)";
            // get sqlite3_stmt
            if (sqlite3_prepare_v2(self.database, sql.UTF8String, -1, &insertStmt, NULL) != SQLITE_OK) {
                return NSLog(@"SQLite stmt prepare error: %s", sqlite3_errmsg(self.database));
            }
        }

        NSError *error = nil;
        // event to JSON
        NSData *data = [NSJSONSerialization dataWithJSONObject:event options:NSJSONWritingPrettyPrinted error:&error];
        if (error) {
            return NSLog(@"JSON Serialization error: %@", error);
        }
        sqlite3_bind_blob(insertStmt, 1, data.bytes, (int)data.length, SQLITE_TRANSIENT);
        if (sqlite3_step(insertStmt) != SQLITE_DONE) {
            return NSLog(@"Insert event into events error");
        }
        // insert success
        self.eventCount++;
    });
}

static NSUInteger lastSelectEventCount = 50;
static sqlite3_stmt *selectStmt = NULL;
- (NSArray<NSString *> *)selectEventForCount:(NSUInteger)count {
    NSMutableArray<NSString *> *events = [NSMutableArray arrayWithCapacity:count];

    dispatch_sync(self.queue, ^{
        // return when local event count is 0
        if (self.eventCount == 0) {
            return ;
        }

        if (count != lastSelectEventCount) {
            lastSelectEventCount = count;
            selectStmt = NULL;
        }
        if (selectStmt) {
            sqlite3_reset(selectStmt);
        } else {
            // selete sql
            NSString *sql = [NSString stringWithFormat:@"SELECT id, event FROM events ORDER BY id ASC LIMIT %lu", (unsigned long)count];
            // sqlite3_stmt
            if (sqlite3_prepare_v2(self.database, sql.UTF8String, -1, &selectStmt, NULL) != SQLITE_OK) {
                return NSLog(@"SQLite stmt prepare error: %s", sqlite3_errmsg(self.database));
            }
        }

        while (sqlite3_step(selectStmt) == SQLITE_ROW) {
            // selete event to NSData object
            NSData *data = [[NSData alloc] initWithBytes:sqlite3_column_blob(selectStmt, 1) length:sqlite3_column_bytes(selectStmt, 1)];
            // data to json
            NSString *jsonString = [[NSString alloc] initWithData:data encoding:NSUTF8StringEncoding];
#ifdef DEBUG
            NSLog(@"%@", jsonString);
#endif
            [events addObject:jsonString];
        }
    });
    return events;
}


- (BOOL)deleteEventsForCount:(NSUInteger)count {
    __block BOOL success = YES;
    dispatch_sync(self.queue, ^{
        // return when local event count is 0
        if (self.eventCount == 0) {
            return ;
        }
        // delete sql string
        NSString *sql = [NSString stringWithFormat:@"DELETE FROM events WHERE id IN (SELECT id FROM events ORDER BY id ASC LIMIT %lu);", (unsigned long)count];
        
        char *errmsg;
        if (sqlite3_exec(self.database, sql.UTF8String, NULL, NULL, &errmsg) != SQLITE_OK) {
            success = NO;
            return NSLog(@"Failed to delete record msg=%s", errmsg);
        }
        self.eventCount = self.eventCount < count ? 0 : self.eventCount - count;
    });
    return success;
}

- (void)queryLocalDatabaseEventCount {
    dispatch_async(self.queue, ^{
        // sql string
        NSString *sql = @"SELECT count(*) FROM events;";
        sqlite3_stmt *stmt = NULL;
        // sqlite3_stmt
        if (sqlite3_prepare_v2(self.database, sql.UTF8String, -1, &stmt, NULL) != SQLITE_OK) {
            return NSLog(@"SQLite stmt prepare error: %s", sqlite3_errmsg(self.database));
        }
        while (sqlite3_step(stmt) == SQLITE_ROW) {
            self.eventCount = sqlite3_column_int(stmt, 0);
        }
    });
}

@end

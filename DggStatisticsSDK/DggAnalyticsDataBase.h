//
//  DggAnalyticsDataBase.h
//  DggStatisticsSDK
//
//  Created by cass的能源诊断系统 on 2021/10/15.
//

#import <Foundation/Foundation.h>
#import <sqlite3.h>

NS_ASSUME_NONNULL_BEGIN

@interface DggAnalyticsDataBase : NSObject

/**
 dataBase path      readonly
*/
@property (nonatomic, copy, readonly) NSString *filePath;

/**
 sqlite3    database
 */
@property (nonatomic) sqlite3   *database;

/**
 local event count
 */
@property (nonatomic) NSUInteger eventCount;

/**
 initialize dataBase
@param  filePath    dataBase path
 
@return DggAnalyticsDataBase
*/
- (instancetype)initWithFilePath:(nullable NSString *)filePath;

/**
 insert Event into the database
 
 @param event       event
 */
- (void)insertEvent:(NSDictionary *)event;

/**
 select event from database
 @param count       count
 */
- (NSArray<NSString *> *)selectEventForCount:(NSUInteger)count;

/**
 delete event from database
 @param count       count
 @return BOOL
 */
- (BOOL)deleteEventsForCount:(NSUInteger)count;

@end

NS_ASSUME_NONNULL_END

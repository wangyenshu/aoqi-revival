// LATER: decompiled from the live library_common.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.common.user
{
   public class FamilyInfo
   {
      
      public static var familyId:int;
      
      public static var displayId:int;
      
      public static var familyName:String;
      
      public static var iconId:int;
      
      public static var level:int;
      
      public static var chiefName:String;
      
      public static var memberType:int;
      
      public static var todayContribution:int;
      
      public static var weekContribution:int;
      
      public static var totalContribution:int;
      
      public static var leftContribution:int;
      
      public static var newcomerContribution:int;
      
      public static var inviteFamilyIds:Array;
      
      public static var jobType:int;
      
      public static var jobTaskFinishNum:int;
      
      public static var jobBonusGainRecord:int;
      
      public static var jobTaskOpenTimes:int;
      
      public static var morningStar:String;
      
      public static var termOfService:int;
      
      public static const MAX_NEWCOMER_CONTRIBUTION:int = 3000;
      
      public static const NEWCOMER_DISPLAY_ID_PREFIX:int = 500000;
      
      public function FamilyInfo()
      {
         super();
      }
      
      public static function get isNewcomerFamily() : Boolean
      {
         return familyId > 20000000 && familyId <= 20010000;
      }
      
      public static function get isMaxNewcomerContribution() : Boolean
      {
         return newcomerContribution >= MAX_NEWCOMER_CONTRIBUTION;
      }
   }
}


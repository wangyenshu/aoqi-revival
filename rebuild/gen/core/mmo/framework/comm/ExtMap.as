// LATER: decompiled from the live library_socketclient.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.framework.comm
{
   import flash.utils.Dictionary;
   
   public class ExtMap
   {
      
      private static var em:Object;
      
      private static var emR:Dictionary;
      
      init();
      
      public function ExtMap()
      {
         super();
      }
      
      public static function getExtMap() : Object
      {
         return em;
      }
      
      public static function getExtName(param1:int) : String
      {
         return emR[param1];
      }
      
      public static function getExtNameFromCmd(param1:String) : String
      {
         return getExtName(getExtIdFromCmd(param1));
      }
      
      public static function getExtId(param1:String) : int
      {
         return em[param1];
      }
      
      public static function getExtIdFromCmd(param1:String) : int
      {
         var _loc2_:int = param1.indexOf("_");
         if(_loc2_ == -1)
         {
            throw new Error("Can not find id from cmd: " + param1);
         }
         return int(param1.substring(0,_loc2_));
      }
      
      private static function init() : void
      {
         var _loc1_:String = null;
         em = new Object();
         em["StartupExtension"] = 0;
         em["UserExtension"] = 1;
         em["PJXExtension"] = 2;
         em["MaterialExtension"] = 3;
         em["BuddyManagerExtension"] = 4;
         em["HolidayExtension"] = 5;
         em["TaskExtension"] = 6;
         em["TitleExtension"] = 11;
         em["SurveyExtension"] = 12;
         em["OneOffExtension"] = 13;
         em["ConnectTestExtension"] = 14;
         em["FbExtension"] = 15;
         em["ArenaExtension"] = 16;
         em["UserDisplayExtension"] = 17;
         em["SmallGameExtension"] = 18;
         em["WarriorTowerExtension"] = 19;
         em["EnergyExtension"] = 20;
         em["VipExtension"] = 21;
         em["PetCollectionExtension"] = 23;
         em["ShootExtension"] = 24;
         em["BuddyExtension"] = 25;
         em["HouseExtension"] = 26;
         em["QiQiExtension"] = 27;
         em["MoneyCatExtension"] = 28;
         em["BossExtension"] = 29;
         em["NpcBuddyExtension"] = 30;
         em["SwimmingExtension"] = 31;
         em["StoneExtension"] = 32;
         em["GiftBagExtension"] = 33;
         em["RealNameExtension"] = 34;
         em["CardExtension"] = 35;
         em["VotingExtension"] = 36;
         em["ActivityExtension"] = 37;
         em["BuddyInviteExtension"] = 38;
         em["SignInExtension"] = 39;
         em["DreamMonsterExtension"] = 40;
         em["DreamTeamExtension"] = 41;
         em["FarmExtension"] = 42;
         em["RollFightExtension"] = 43;
         em["MultiPetMeleeExtension"] = 44;
         em["LuanDouPetExtension"] = 45;
         em["HuaHuaExtension"] = 46;
         em["SpecialTrainExtension"] = 47;
         em["FreshManExtension"] = 48;
         em["MichelinExtension"] = 49;
         em["FanFanExtension"] = 50;
         em["TingTingExtension"] = 51;
         em["TempExtension"] = 52;
         em["DaXunYouExtension"] = 53;
         em["QuizeExtension"] = 54;
         em["AntiAddictionExtension"] = 55;
         em["MoneyExtension"] = 56;
         em["GreatSeaRouteExtension"] = 57;
         em["FisheryExtension"] = 58;
         em["TTExtension"] = 59;
         em["TransfigurationExtension"] = 60;
         em["TSExtension"] = 61;
         em["MailBoxExtension"] = 62;
         em["RidePetExtension"] = 63;
         em["BaTianExtension"] = 64;
         em["PetTowerExtension"] = 65;
         em["ExtremeTrainExtention"] = 66;
         em["TowerExtention"] = 67;
         em["SecretStoreExtension"] = 68;
         em["LuckGodExtension"] = 69;
         em["StarlitPalaceExtension"] = 70;
         em["FlyExtension"] = 71;
         em["KPExtension"] = 72;
         em["StockExtension"] = 73;
         em["MasterApprenticeExtension"] = 74;
         em["AllStarExtension"] = 75;
         em["UserBuffExtension"] = 76;
         em["SingleBossExtension"] = 77;
         em["DragonTownExtension"] = 78;
         em["DragonTownFightExtension"] = 79;
         em["BreachFormationExtension"] = 80;
         em["CampFightExtension"] = 81;
         em["SuperStarExtension"] = 82;
         em["BudDomainExtension"] = 83;
         em["LotteryExtension"] = 84;
         em["SuperTeamExtension"] = 85;
         em["FarmActivityExtension"] = 86;
         em["MainPetUltraEvolveExtension"] = 87;
         em["VipActivityExtension"] = 88;
         em["PayActivityExtension"] = 89;
         em["NewTempActivityExtension"] = 90;
         em["LoginActivityExtension"] = 91;
         em["DailyRankExtension"] = 92;
         em["AoQiZhanJiExtension"] = 93;
         em["FairyPkExtension"] = 94;
         em["TeamExtension"] = 95;
         em["ChatExtension"] = 96;
         em["CampFightV2Extension"] = 97;
         em["GiftBoxExtension"] = 98;
         em["RecommendExtension"] = 99;
         em["PetParkExtension"] = 100;
         em["DuelGroupExtension"] = 101;
         em["HeroIslandExtension"] = 102;
         em["CommentExtension"] = 103;
         em["GymExtension"] = 104;
         em["UnderCityExtension"] = 105;
         em["AuctionCenterExtension"] = 106;
         em["SendPetGiftExtension"] = 107;
         em["AoqiSafeExtension"] = 108;
         em["NobleClubExtension"] = 109;
         em["XiaoMoEvolveExtension"] = 110;
         em["AoQiLabelExtension"] = 111;
         em["TreasureExtension"] = 112;
         em["PokerExtension"] = 113;
         em["JewelExtension"] = 114;
         em["TimelinessExtension"] = 115;
         em["StallExtension"] = 116;
         em["AchievementExtension"] = 117;
         em["RenameExtension"] = 118;
         em["AllRoundPKExtension"] = 119;
         em["LiveCommentingExtension"] = 120;
         em["MasterExtension"] = 121;
         em["HunTianTrainingExtension"] = 122;
         em["QuestionNaireExtension"] = 123;
         em["SetGainExtension"] = 124;
         em["HomeLandExtension"] = 125;
         em["PetTryUseExtension"] = 126;
         em["FightDrillFieldExtension"] = 127;
         em["WeeklyStarExtension"] = 128;
         em["RideExtension"] = 129;
         em["AytxExtension"] = 1000;
         em["ZhanHunExtension"] = 1001;
         em["SeaKingExtension"] = 1002;
         em["GetPetExtension"] = 1003;
         em["TeamFightExtension"] = 1004;
         em["TempActivityExtension"] = 1005;
         em["RoutineExtension"] = 1006;
         em["ConfigurableActivityExtension"] = 1007;
         em["TimelinessActExtension"] = 1008;
         em["ChallengeExtension"] = 1009;
         em["RichManExtension"] = 1010;
         em["MatchExtension"] = 1011;
         em["RankV2Extension"] = 1012;
         em["GameCenterExtendtion"] = 1013;
         em["PetBarExtension"] = 1014;
         em["LeagueExtension"] = 1015;
         em["LeagueTaskExtension"] = 1016;
         em["RacingGameExtension"] = 1018;
         em["SimpleActExtension"] = 1019;
         em["PetSkinExtension"] = 1020;
         em["ChallengeExtensionV2"] = 1024;
         em["TTV2Extension"] = 1031;
         emR = new Dictionary();
         for(_loc1_ in em)
         {
            emR[em[_loc1_]] = _loc1_;
         }
      }
   }
}


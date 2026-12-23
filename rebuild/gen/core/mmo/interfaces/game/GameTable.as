// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.game
{
   public class GameTable
   {
      
      public static const GAME_MAKE_LANTERN:int = 1;
      
      public static const GAME_FLY_CAT:int = 2;
      
      public static const GAME_LLK:int = 3;
      
      public static const GAME_AOLAVSDASERTE:int = 4;
      
      public static const GAME_MONKEY_ROPEDANCER:int = 5;
      
      public static const GAME_DRAGON_BOAT:int = 6;
      
      public static const GAME_HELLO_YABIJIYIJI:int = 7;
      
      public static const GAME_FLY_PRINCE:int = 8;
      
      public static const GAME_HELLO_WHODISAPPEAR:int = 9;
      
      public static const GAME_HELLO_LITTLE2MORE:int = 10;
      
      public static const GAME_HELLO_RULEANALYSE:int = 11;
      
      public static const GAME_RECYCLE_GAME:int = 12;
      
      public static const GAME_SHOOT_GAME:int = 13;
      
      public static const GAME_MAKECAKE_GAME:int = 14;
      
      public static const GAME_SLAMDUNK_GAME:int = 15;
      
      public static const GAME_YINIJUMP_GAME:int = 16;
      
      public static const GAME_MAKEMOONCAKE_GAME:int = 17;
      
      private static const GAME_ID2INFO:Object = {
         1:{"sceneName":"gameMakelantern"},
         2:{"sceneName":"gameFlyCat"},
         3:{"sceneName":"gameLlk"},
         4:{"sceneName":"gameAolaVsDaserte"},
         5:{"sceneName":"gameRopedancer"},
         6:{"sceneName":"gameDragonBoat"},
         7:{"sceneName":"gameHelloYabijiyiji"},
         8:{"sceneName":"gameFlyPrince"},
         9:{"sceneName":"gameHelloWhodisappear"},
         10:{"sceneName":"gameHelloLittle2more"},
         11:{"sceneName":"gameHelloRuleanalyse"},
         12:{"sceneName":"gameRecycleGame"},
         13:{"sceneName":"gameShootGame"},
         14:{"sceneName":"gameMakeCake"},
         15:{"sceneName":"gameSlamDunk"},
         16:{"sceneName":"gameYiNiJump"},
         17:{"sceneName":"gameMakeMooncake"}
      };
      
      public function GameTable()
      {
         super();
      }
      
      public static function getSceneNameByGameId(param1:int) : String
      {
         var _loc2_:Object = GAME_ID2INFO[param1] as Object;
         if(null == _loc2_)
         {
            return null;
         }
         var _loc3_:String = _loc2_.sceneName;
         return _loc3_.toString();
      }
   }
}


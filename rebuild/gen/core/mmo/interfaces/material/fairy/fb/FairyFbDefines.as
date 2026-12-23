// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.material.fairy.fb
{
   import flash.system.ApplicationDomain;
   
   public class FairyFbDefines
   {
      
      private static var fbDefines:Object;
      
      private static var fbSubDefines:Object;
      
      private static var fb2SubFbMap:Object;
      
      private static var cls:Class = ApplicationDomain.currentDomain.getDefinition("mmo.fairyconfig.FairyFbDatas") as Class;
      
      private static var _xml:XML = cls["xml_fb"];
      
      public function FairyFbDefines()
      {
         super();
      }
      
      private static function parseConfig() : void
      {
         var _loc2_:XML = null;
         var _loc3_:int = 0;
         var _loc4_:FairyFbDefine = null;
         var _loc5_:XML = null;
         var _loc6_:String = null;
         var _loc7_:int = 0;
         var _loc8_:int = 0;
         var _loc9_:Array = null;
         var _loc10_:XML = null;
         var _loc11_:Array = null;
         var _loc12_:XML = null;
         var _loc13_:FairyFbGateDefine = null;
         var _loc14_:String = null;
         fbDefines = {};
         fbSubDefines = {};
         var _loc1_:XMLList = _xml.fbPage.fb;
         for each(_loc2_ in _loc1_)
         {
            _loc3_ = int(_loc2_.@fbId);
            _loc4_ = new FairyFbDefine(_loc2_.@fbId,_loc2_.@fbName,_loc2_.@fbBgId,_loc2_.@fbIntro,_loc2_.@preFb,_loc2_.@fbType,_loc2_.@onLine,_loc2_.@fightPower,_loc2_.@team,_loc2_.@helpMethod);
            fbDefines[_loc3_.toString()] = _loc4_;
            for each(_loc5_ in _loc2_.subFb)
            {
               _loc6_ = _loc3_.toString() + "_" + _loc5_.@subFbId;
               _loc7_ = int(_loc5_.@fightBgId);
               _loc8_ = int(_loc5_.@subFbBgId);
               _loc9_ = [];
               for each(_loc10_ in _loc5_.gate)
               {
                  _loc11_ = [];
                  for each(_loc12_ in _loc10_.monster)
                  {
                     _loc14_ = _loc12_.@monsterList;
                     _loc11_.push(_loc14_);
                  }
                  _loc13_ = new FairyFbGateDefine(_loc3_,_loc5_.@subFbId,_loc10_.@gateId,_loc11_);
                  _loc9_.push(_loc13_);
               }
               fbSubDefines[_loc6_] = new FairySubFbDefine(_loc3_,_loc5_.@subFbId,_loc5_.@subFbName,_loc5_.@condition,_loc5_.@consume,_loc5_.@viewPrize,_loc8_,_loc7_,_loc5_.@maxFightGate,_loc5_.@playerExp,_loc9_);
            }
         }
      }
      
      public static function getFbDefineById(param1:int) : FairyFbDefine
      {
         if(fbDefines == null || fbSubDefines == null)
         {
            parseConfig();
         }
         if(!fbDefines.hasOwnProperty(param1))
         {
            throw new Error("没有找到一级副本定义!");
         }
         return fbDefines[param1];
      }
      
      public static function getSubFbDefineById(param1:int, param2:int) : FairySubFbDefine
      {
         if(fbDefines == null || fbSubDefines == null)
         {
            parseConfig();
         }
         var _loc3_:String = param1 + "_" + param2;
         if(!fbSubDefines.hasOwnProperty(_loc3_))
         {
            throw new Error("没有找到二级副本定义!" + _loc3_);
         }
         return fbSubDefines[_loc3_];
      }
      
      public static function getFbSubDefines(param1:int) : Array
      {
         if(fbDefines == null || fbSubDefines == null)
         {
            parseConfig();
         }
         if(fb2SubFbMap == null)
         {
            initMap();
         }
         if(!fb2SubFbMap.hasOwnProperty(param1))
         {
            throw new Error("没有找到一级副本定义!" + param1);
         }
         return fb2SubFbMap[param1];
      }
      
      public static function getFbDefinesByType(param1:String) : Array
      {
         var _loc3_:FairyFbDefine = null;
         if(fbDefines == null || fbSubDefines == null)
         {
            parseConfig();
         }
         var _loc2_:Array = [];
         for each(_loc3_ in fbDefines)
         {
            if(_loc3_.isOnline)
            {
               if(_loc3_.type == param1)
               {
                  _loc2_.push(_loc3_);
               }
            }
         }
         return _loc2_;
      }
      
      private static function initMap() : void
      {
         var _loc1_:FairySubFbDefine = null;
         fb2SubFbMap = {};
         for each(_loc1_ in fbSubDefines)
         {
            if(fb2SubFbMap.hasOwnProperty(_loc1_.fbId))
            {
               fb2SubFbMap[_loc1_.fbId].push(_loc1_);
            }
            else
            {
               fb2SubFbMap[_loc1_.fbId] = [_loc1_];
            }
         }
      }
   }
}


// LATER: decompiled from the live library_common.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.common.loop
{
   import com.fairygui.GComponent;
   import com.fairygui.GObject;
   import flash.display.Sprite;
   import mmo.common.DisplayUtil;
   
   public class LoopIconUtil
   {
      
      private static var _arrayPlayerData:Array = [];
      
      public function LoopIconUtil()
      {
         super();
      }
      
      public static function setIconLoop(param1:*, param2:Array, param3:Number = 60, param4:Number = 2) : void
      {
         var _loc5_:* = undefined;
         if(param1 == null || param2 == null || param2.length <= 0)
         {
            return;
         }
         DisplayUtil.clearContainer(param1);
         var _loc6_:Boolean = param1 is GObject;
         if(_loc6_)
         {
            _loc5_ = new GComponent();
         }
         else
         {
            _loc5_ = new Sprite();
         }
         param1.addChild(_loc5_);
         var _loc7_:LoopIconPlayer = new LoopIconPlayer();
         _loc7_.setIcon(_loc5_,param2,param3,param4);
         cleanDiePlayer();
         _arrayPlayerData.push(_loc7_);
      }
      
      public static function setPetIconLoop(param1:*, param2:Array, param3:Number = 60, param4:Number = 2) : void
      {
         if(param1 == null || param2 == null || param2.length <= 0)
         {
            return;
         }
         var _loc5_:Array = [];
         var _loc6_:int = 0;
         while(_loc6_ < param2.length)
         {
            _loc5_.push("100:" + param2[_loc6_] + ":1");
            _loc6_++;
         }
         setIconLoop(param1,_loc5_,param3,param4);
      }
      
      public static function releaseAllPlayer() : void
      {
         var _loc1_:LoopIconPlayer = null;
         var _loc2_:int = _arrayPlayerData.length - 1;
         while(_loc2_ >= 0)
         {
            _loc1_ = _arrayPlayerData[_loc2_];
            if(_loc1_ != null)
            {
               if(!_loc1_.isDie())
               {
                  _loc1_.dispose();
               }
               _arrayPlayerData.splice(_loc2_,1);
            }
            _loc2_--;
         }
         _arrayPlayerData = [];
      }
      
      private static function cleanDiePlayer() : void
      {
         var _loc1_:LoopIconPlayer = null;
         var _loc2_:int = _arrayPlayerData.length - 1;
         while(_loc2_ >= 0)
         {
            _loc1_ = _arrayPlayerData[_loc2_];
            if(Boolean(_loc1_) && _loc1_.isDie())
            {
               _arrayPlayerData.splice(_loc2_,1);
            }
            _loc2_--;
         }
      }
      
      public static function setIconLoopByRenderFun(param1:*, param2:Array, param3:Function) : void
      {
         var _loc4_:* = undefined;
         if(param1 == null || param2 == null || param2.length <= 0)
         {
            return;
         }
         DisplayUtil.clearContainer(param1);
         var _loc5_:Boolean = param1 is GObject;
         if(_loc5_)
         {
            _loc4_ = new GComponent();
         }
         else
         {
            _loc4_ = new Sprite();
         }
         param1.addChild(_loc4_);
         var _loc6_:LoopIconPlayer = new LoopIconPlayer(param3);
         _loc6_.setIcon(_loc4_,param2);
         cleanDiePlayer();
         _arrayPlayerData.push(_loc6_);
      }
   }
}


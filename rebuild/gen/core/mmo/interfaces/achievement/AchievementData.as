// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.achievement
{
   public class AchievementData
   {
      
      private static const ELEMENT_NUM:int = 40;
      
      public static const INVALID_PROGRESS:Array = new Array(ELEMENT_NUM);
      
      initStatic();
      
      private var _define:AchievementDefine;
      
      private var _progress:Array;
      
      private var _completed:Boolean;
      
      public function AchievementData(param1:AchievementDefine, param2:Object)
      {
         super();
         this._define = param1;
         if(param2 != null)
         {
            this._completed = param2["hf"];
            this._progress = param2["cps"];
         }
         else
         {
            this._completed = false;
            this._progress = INVALID_PROGRESS;
         }
      }
      
      private static function initStatic() : void
      {
         var _loc1_:int = 0;
         while(_loc1_ < ELEMENT_NUM)
         {
            INVALID_PROGRESS[_loc1_] = 0;
            _loc1_++;
         }
      }
      
      public function get define() : AchievementDefine
      {
         return this._define;
      }
      
      public function get progress() : Array
      {
         return this._progress;
      }
      
      public function set progress(param1:Array) : void
      {
         this._progress = param1;
      }
      
      public function get completed() : Boolean
      {
         return this._completed;
      }
      
      private function checkServerData() : void
      {
         var _loc1_:String = null;
         if(this._progress.length != this._define.num)
         {
            _loc1_ = "后端进度数组长度不配置！ ";
            _loc1_ = _loc1_ + "id: " + this._define.id + "; ";
            _loc1_ = _loc1_ + "name: " + this._define.name + "; ";
            _loc1_ = _loc1_ + "config length: " + this._define.num + "; ";
            _loc1_ = _loc1_ + "server length: " + this._progress.length + "; ";
            throw new Error(_loc1_);
         }
      }
   }
}


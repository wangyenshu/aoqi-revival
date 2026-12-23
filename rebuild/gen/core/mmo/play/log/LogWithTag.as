// LATER: decompiled from the live play.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.play.log
{
   public class LogWithTag
   {
      
      private var _tag:String;
      
      private var _enabled:Boolean;
      
      public function LogWithTag(param1:String, param2:Boolean = true)
      {
         super();
         this._tag = param1;
         this._enabled = param2;
      }
      
      public function v(... rest) : void
      {
         this.print(Log.TYPE_VERBOSE,this._tag,rest);
      }
      
      public function d(... rest) : void
      {
         this.print(Log.TYPE_DEBUG,this._tag,rest);
      }
      
      public function i(... rest) : void
      {
         this.print(Log.TYPE_INFO,this._tag,rest);
      }
      
      public function w(... rest) : void
      {
         this.print(Log.TYPE_WARN,this._tag,rest);
      }
      
      public function e(... rest) : void
      {
         this.print(Log.TYPE_ERROR,this._tag,rest);
      }
      
      internal function print(param1:String, param2:String, param3:Array) : void
      {
         if(this._enabled)
         {
            Log.print(param1,param2,param3);
         }
      }
   }
}


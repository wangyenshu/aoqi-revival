// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.mood
{
   public class UserMood
   {
      
      private var _define:Mood;
      
      private var _overDueDate:Date;
      
      private var _admirationCount:Number;
      
      private var _isUsing:Boolean;
      
      public function UserMood(param1:Mood, param2:Date, param3:Number, param4:Boolean)
      {
         super();
         this._define = param1;
         this._overDueDate = param2;
         this._admirationCount = param3;
         this._isUsing = param4;
      }
      
      public function get overDueDate() : Date
      {
         return this._overDueDate;
      }
      
      public function get admirationCount() : Number
      {
         return this._admirationCount;
      }
      
      public function get isUsing() : Boolean
      {
         return this._isUsing;
      }
      
      public function get define() : Mood
      {
         return this._define;
      }
   }
}


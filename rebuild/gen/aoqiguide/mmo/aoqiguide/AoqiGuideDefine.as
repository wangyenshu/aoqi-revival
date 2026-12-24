// LATER: decompiled from the live aoqiguide/aoqiguideservice.swf (the 2014 copy is lost), written by tools/gen_module.py.
package mmo.aoqiguide
{
   import mmo.aoqiguide.achievetarget.IAchieveTarget;
   import mmo.aoqiguide.guide.IGuide;
   
   public class AoqiGuideDefine
   {
      
      public var _id:int;
      
      public var _fightPower:int;
      
      public var _taskId:int;
      
      public var _isShowMovie:Boolean;
      
      public var _achieveTarget:IAchieveTarget;
      
      public var _guide:IGuide;
      
      public function AoqiGuideDefine(param1:int, param2:int, param3:int, param4:Boolean, param5:IAchieveTarget, param6:IGuide)
      {
         super();
         this._id = param1;
         this._fightPower = param2;
         this._taskId = param3;
         this._isShowMovie = param4;
         this._achieveTarget = param5;
         this._guide = param6;
      }
   }
}


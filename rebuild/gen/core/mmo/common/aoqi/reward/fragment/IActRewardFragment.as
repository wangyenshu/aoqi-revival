// LATER: decompiled from the live library_common.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.common.aoqi.reward.fragment
{
   import mmo.common.aoqi.reward.fragment.piece.ActRewardInfoPiece;
   
   public interface IActRewardFragment
   {
      
      function setConfig(param1:*) : void;
      
      function setData(param1:*) : void;
      
      function get configInfo() : ActRewardInfoPiece;
      
      function get dataInfo() : ActRewardInfoPiece;
      
      function bindServerKey(param1:String) : void;
      
      function get serverKey() : String;
      
      function selfChange(param1:*) : void;
      
      function isBeyondConfig() : Boolean;
      
      function toString() : String;
   }
}


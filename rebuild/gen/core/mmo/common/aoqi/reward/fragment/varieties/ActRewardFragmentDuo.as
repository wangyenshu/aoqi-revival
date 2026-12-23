// LATER: decompiled from the live library_common.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.common.aoqi.reward.fragment.varieties
{
   import mmo.common.aoqi.reward.fragment.IActRewardFragment;
   import mmo.common.aoqi.reward.fragment.piece.ActRewardInfoPiece;
   
   public class ActRewardFragmentDuo implements IActRewardFragment
   {
      
      protected var _configP:ActRewardInfoPiece = new ActRewardInfoPiece();
      
      protected var _dataP:ActRewardInfoPiece = new ActRewardInfoPiece();
      
      private var _serverKey:String = "";
      
      public function ActRewardFragmentDuo()
      {
         super();
      }
      
      public function setConfig(param1:*) : void
      {
         this._configP.value = param1;
      }
      
      public function get configInfo() : ActRewardInfoPiece
      {
         return this._configP;
      }
      
      public function get dataInfo() : ActRewardInfoPiece
      {
         return this._dataP;
      }
      
      public function setData(param1:*) : void
      {
         this._dataP.value = param1;
      }
      
      public function selfChange(param1:*) : void
      {
         this._dataP.selfChange(param1);
      }
      
      public function bindServerKey(param1:String) : void
      {
         this._serverKey = param1;
      }
      
      public function get serverKey() : String
      {
         return this._serverKey;
      }
      
      public function isBeyondConfig() : Boolean
      {
         return false;
      }
      
      public function toString() : String
      {
         return "";
      }
   }
}


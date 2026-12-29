import 'package:zeus_api/src/model/admin_session.dart';
import 'package:zeus_api/src/model/admin_session_page.dart';
import 'package:zeus_api/src/model/admin_station.dart';
import 'package:zeus_api/src/model/admin_station_all_of_active_sessions.dart';
import 'package:zeus_api/src/model/admin_support_summary.dart';
import 'package:zeus_api/src/model/admin_support_ticket.dart';
import 'package:zeus_api/src/model/admin_support_ticket_all_of_user.dart';
import 'package:zeus_api/src/model/admin_user.dart';
import 'package:zeus_api/src/model/admin_user_card.dart';
import 'package:zeus_api/src/model/admin_user_input.dart';
import 'package:zeus_api/src/model/admin_user_page.dart';
import 'package:zeus_api/src/model/admin_user_page_counts.dart';
import 'package:zeus_api/src/model/admin_user_update.dart';
import 'package:zeus_api/src/model/audit_actor.dart';
import 'package:zeus_api/src/model/audit_page.dart';
import 'package:zeus_api/src/model/audit_record.dart';
import 'package:zeus_api/src/model/auth_tokens.dart';
import 'package:zeus_api/src/model/camera.dart';
import 'package:zeus_api/src/model/charging_session.dart';
import 'package:zeus_api/src/model/command_outcome.dart';
import 'package:zeus_api/src/model/connector.dart';
import 'package:zeus_api/src/model/connector_input.dart';
import 'package:zeus_api/src/model/create_refund_request.dart';
import 'package:zeus_api/src/model/device_registration.dart';
import 'package:zeus_api/src/model/edit_support_message_request.dart';
import 'package:zeus_api/src/model/list_admin_support_tickets200_response.dart';
import 'package:zeus_api/src/model/list_support_messages200_response.dart';
import 'package:zeus_api/src/model/list_support_tickets200_response.dart';
import 'package:zeus_api/src/model/list_wallet_transactions200_response.dart';
import 'package:zeus_api/src/model/me.dart';
import 'package:zeus_api/src/model/network_stats.dart';
import 'package:zeus_api/src/model/network_stats_stations_inner.dart';
import 'package:zeus_api/src/model/opex_input.dart';
import 'package:zeus_api/src/model/otp_request.dart';
import 'package:zeus_api/src/model/otp_verify_request.dart';
import 'package:zeus_api/src/model/partner_dashboard.dart';
import 'package:zeus_api/src/model/partner_document.dart';
import 'package:zeus_api/src/model/partner_payouts.dart';
import 'package:zeus_api/src/model/partner_payouts_items_inner.dart';
import 'package:zeus_api/src/model/partner_profile.dart';
import 'package:zeus_api/src/model/partner_profile_input.dart';
import 'package:zeus_api/src/model/payout_input.dart';
import 'package:zeus_api/src/model/problem.dart';
import 'package:zeus_api/src/model/rate_support_ticket_request.dart';
import 'package:zeus_api/src/model/refresh_request.dart';
import 'package:zeus_api/src/model/refund.dart';
import 'package:zeus_api/src/model/saved_card.dart';
import 'package:zeus_api/src/model/session_client.dart';
import 'package:zeus_api/src/model/session_page.dart';
import 'package:zeus_api/src/model/start_session_request.dart';
import 'package:zeus_api/src/model/station.dart';
import 'package:zeus_api/src/model/station_input.dart';
import 'package:zeus_api/src/model/station_month.dart';
import 'package:zeus_api/src/model/station_month_opex_inner.dart';
import 'package:zeus_api/src/model/station_stats.dart';
import 'package:zeus_api/src/model/station_stats_connectors_inner.dart';
import 'package:zeus_api/src/model/station_summary.dart';
import 'package:zeus_api/src/model/stats_bucket.dart';
import 'package:zeus_api/src/model/stats_totals.dart';
import 'package:zeus_api/src/model/stream_token.dart';
import 'package:zeus_api/src/model/support_message.dart';
import 'package:zeus_api/src/model/support_ticket.dart';
import 'package:zeus_api/src/model/support_ticket_input.dart';
import 'package:zeus_api/src/model/tariff.dart';
import 'package:zeus_api/src/model/tariff_change.dart';
import 'package:zeus_api/src/model/topup.dart';
import 'package:zeus_api/src/model/topup_input.dart';
import 'package:zeus_api/src/model/wallet.dart';
import 'package:zeus_api/src/model/wallet_transaction.dart';

final _regList = RegExp(r'^List<(.*)>$');
final _regSet = RegExp(r'^Set<(.*)>$');
final _regMap = RegExp(r'^Map<String,(.*)>$');

  ReturnType deserialize<ReturnType, BaseType>(dynamic value, String targetType, {bool growable= true}) {
      switch (targetType) {
        case 'String':
          return '$value' as ReturnType;
        case 'int':
          return (value is int ? value : int.parse('$value')) as ReturnType;
        case 'bool':
          if (value is bool) {
            return value as ReturnType;
          }
          final valueString = '$value'.toLowerCase();
          return (valueString == 'true' || valueString == '1') as ReturnType;
        case 'double':
          return (value is double ? value : double.parse('$value')) as ReturnType;
        case 'AdminSession':
          return AdminSession.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'AdminSessionPage':
          return AdminSessionPage.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'AdminStation':
          return AdminStation.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'AdminStationAllOfActiveSessions':
          return AdminStationAllOfActiveSessions.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'AdminSupportSummary':
          return AdminSupportSummary.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'AdminSupportTicket':
          return AdminSupportTicket.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'AdminSupportTicketAllOfUser':
          return AdminSupportTicketAllOfUser.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'AdminUser':
          return AdminUser.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'AdminUserCard':
          return AdminUserCard.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'AdminUserInput':
          return AdminUserInput.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'AdminUserPage':
          return AdminUserPage.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'AdminUserPageCounts':
          return AdminUserPageCounts.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'AdminUserUpdate':
          return AdminUserUpdate.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'AuditActor':
          return AuditActor.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'AuditPage':
          return AuditPage.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'AuditRecord':
          return AuditRecord.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'AuthTokens':
          return AuthTokens.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'Camera':
          return Camera.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'ChargingSession':
          return ChargingSession.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'CommandOutcome':
          return CommandOutcome.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'Connector':
          return Connector.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'ConnectorInput':
          return ConnectorInput.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'ConnectorStatus':
          
          
        case 'ConnectorType':
          
          
        case 'CreateRefundRequest':
          return CreateRefundRequest.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'DeviceRegistration':
          return DeviceRegistration.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'EditSupportMessageRequest':
          return EditSupportMessageRequest.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'ListAdminSupportTickets200Response':
          return ListAdminSupportTickets200Response.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'ListSupportMessages200Response':
          return ListSupportMessages200Response.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'ListSupportTickets200Response':
          return ListSupportTickets200Response.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'ListWalletTransactions200Response':
          return ListWalletTransactions200Response.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'Me':
          return Me.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'NetworkStats':
          return NetworkStats.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'NetworkStatsStationsInner':
          return NetworkStatsStationsInner.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'OpexInput':
          return OpexInput.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'OtpRequest':
          return OtpRequest.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'OtpVerifyRequest':
          return OtpVerifyRequest.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'PartnerDashboard':
          return PartnerDashboard.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'PartnerDocument':
          return PartnerDocument.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'PartnerPayouts':
          return PartnerPayouts.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'PartnerPayoutsItemsInner':
          return PartnerPayoutsItemsInner.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'PartnerProfile':
          return PartnerProfile.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'PartnerProfileInput':
          return PartnerProfileInput.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'PayoutInput':
          return PayoutInput.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'Problem':
          return Problem.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'RateSupportTicketRequest':
          return RateSupportTicketRequest.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'RefreshRequest':
          return RefreshRequest.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'Refund':
          return Refund.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'Role':
          
          
        case 'SavedCard':
          return SavedCard.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'SessionClient':
          return SessionClient.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'SessionPage':
          return SessionPage.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'SessionStatus':
          
          
        case 'StartSessionRequest':
          return StartSessionRequest.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'Station':
          return Station.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'StationInput':
          return StationInput.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'StationMonth':
          return StationMonth.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'StationMonthOpexInner':
          return StationMonthOpexInner.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'StationStats':
          return StationStats.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'StationStatsConnectorsInner':
          return StationStatsConnectorsInner.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'StationSummary':
          return StationSummary.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'StatsBucket':
          return StatsBucket.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'StatsTotals':
          return StatsTotals.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'StreamToken':
          return StreamToken.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'SupportMessage':
          return SupportMessage.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'SupportTicket':
          return SupportTicket.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'SupportTicketInput':
          return SupportTicketInput.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'SupportTopic':
          
          
        case 'Tariff':
          return Tariff.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'TariffChange':
          return TariffChange.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'Topup':
          return Topup.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'TopupInput':
          return TopupInput.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'Wallet':
          return Wallet.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'WalletTransaction':
          return WalletTransaction.fromJson(value as Map<String, dynamic>) as ReturnType;
        default:
          RegExpMatch? match;

          if (value is List && (match = _regList.firstMatch(targetType)) != null) {
            targetType = match![1]!; // ignore: parameter_assignments
            return value
              .map<BaseType>((dynamic v) => deserialize<BaseType, BaseType>(v, targetType, growable: growable))
              .toList(growable: growable) as ReturnType;
          }
          if (value is Set && (match = _regSet.firstMatch(targetType)) != null) {
            targetType = match![1]!; // ignore: parameter_assignments
            return value
              .map<BaseType>((dynamic v) => deserialize<BaseType, BaseType>(v, targetType, growable: growable))
              .toSet() as ReturnType;
          }
          if (value is Map && (match = _regMap.firstMatch(targetType)) != null) {
            targetType = match![1]!.trim(); // ignore: parameter_assignments
            return Map<String, BaseType>.fromIterables(
              value.keys as Iterable<String>,
              value.values.map((dynamic v) => deserialize<BaseType, BaseType>(v, targetType, growable: growable)),
            ) as ReturnType;
          }
          break;
    }
    throw Exception('Cannot deserialize');
  }
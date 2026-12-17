import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:urclinic_clinic_app/app/app.dart';
import 'package:urclinic_clinic_app/app/di.dart';
import 'package:urclinic_clinic_app/app/shell/shell_today_page.dart';
import 'package:urclinic_clinic_app/core/config/app_config.dart';
import 'package:urclinic_clinic_app/core/connectivity/connectivity_monitor.dart';
import 'package:urclinic_clinic_app/core/design_system/widgets/app_button.dart';
import 'package:urclinic_clinic_app/core/design_system/widgets/app_header.dart';
import 'package:urclinic_clinic_app/core/design_system/widgets/app_tab_bar.dart';
import 'package:urclinic_clinic_app/core/design_system/widgets/app_text_field.dart';
import 'package:urclinic_clinic_app/core/design_system/widgets/skeleton.dart';
import 'package:urclinic_clinic_app/core/di/service_locator.dart';
import 'package:urclinic_clinic_app/core/network/api_session.dart';
import 'package:urclinic_clinic_app/core/time/clock.dart';
import 'package:urclinic_clinic_app/features/all_appointments/presentation/pages/all_appointments_page.dart';
import 'package:urclinic_clinic_app/features/auth/presentation/widgets/auth_layout.dart';
import 'package:urclinic_clinic_app/features/branches/presentation/cubit/branch_cubit.dart';
import 'package:urclinic_clinic_app/features/notifications/data/datasources/mock_notification_permission.dart';
import 'package:urclinic_clinic_app/features/notifications/domain/repositories/notification_permission.dart';
import 'package:urclinic_clinic_app/features/patients/presentation/pages/patients_page.dart';
import 'package:urclinic_clinic_app/features/patients/presentation/widgets/patient_card.dart';
import 'package:urclinic_clinic_app/features/schedule/presentation/pages/phone_booking_page.dart';
import 'package:urclinic_clinic_app/features/schedule/presentation/pages/schedule_page.dart';
import 'package:urclinic_clinic_app/features/today/presentation/cubit/today_cubit.dart';
import 'package:urclinic_clinic_app/features/today/presentation/pages/attendance_page.dart';
import 'package:urclinic_clinic_app/features/today/presentation/pages/today_page.dart';

import '../helpers/fake_http.dart';
import '../helpers/pump_app.dart';

void main() {
  late _Clock clock;

  setUpAll(initLocalizationForTests);
  setUp(() async {
    FlutterSecureStorage.setMockInitialValues({});
    await configureDependencies();
    await sl.unregister<Clock>();
    clock = _Clock();
    sl.registerSingleton<Clock>(clock);
    await sl.unregister<ConnectivityMonitor>();
    sl.registerSingleton<ConnectivityMonitor>(MockConnectivityMonitor());
    await sl.unregister<NotificationPermission>();
    sl.registerSingleton<NotificationPermission>(
      MockNotificationPermission(initial: PushPermission.granted),
    );
  });
  tearDown(() => sl.reset(dispose: false));

  void connectedTest(
    String description,
    Future<void> Function(WidgetTester) body,
  ) {
    testWidgets(description, (tester) async {
      try {
        await body(tester);
      } finally {
        await tester.pumpWidget(const SizedBox.shrink());
        sl<Dio>().close(force: true);
      }
    }, timeout: const Timeout(Duration(seconds: 25)));
  }

  Future<void> start(WidgetTester tester, FakeHttpAdapter adapter) async {
    sl<Dio>().httpClientAdapter = adapter;
    await sl<ApiSession>().restore();
    tester.setLayout(size: defaultViewport);
    await tester.pumpWidget(
      localizedTestRoot(locale: const Locale('en'), child: const App()),
    );
    await tester.pumpUntilLocalized();
    await tester.pumpAndSettle();
  }

  connectedTest(
    'opens the original Today tab, retries bootstrap and switches branches',
    (tester) async {
      final loginResponse = Completer<ResponseBody>();
      final bootstrapResponse = Completer<ResponseBody>();
      final logoutResponse = Completer<ResponseBody>();
      var bootstrapAttempts = 0;
      final adapter = FakeHttpAdapter((request) {
        expectSync(request.uri.path, '/v1/clinic${request.path}');
        switch (request.path) {
          case '/login':
            expectSync(request.method, 'POST');
            expectSync(request.headers['Authorization'], isNull);
            expectSync(request.data, {
              'email': 'clinic@example.test',
              'password': 'test-password',
            });
            return loginResponse.future;
          case '/bootstrap':
            expectSync(request.method, 'GET');
            expectSync(request.headers['Authorization'], 'Bearer test-token');
            bootstrapAttempts++;
            return switch (bootstrapAttempts) {
              1 => jsonResponse(503, {'message': 'unavailable'}),
              2 => bootstrapResponse.future,
              _ => throw StateError('Unexpected bootstrap request'),
            };
          case '/logout':
            expectSync(request.method, 'POST');
            expectSync(request.headers['Authorization'], 'Bearer test-token');
            return logoutResponse.future;
        }
        throw StateError('Unexpected endpoint');
      });
      await start(tester, adapter);
      await tester.enterText(
        find.byType(EditableText).at(0),
        'clinic@example.test',
      );
      await tester.enterText(find.byType(EditableText).at(1), 'test-password');
      final login = find.widgetWithText(AppButton, 'Log in');
      await tester.tap(login);
      await tester.pumpAndSettle();
      expect(tester.widget<AppButton>(login).disabledReason, 'Loading');
      loginResponse.complete(jsonResponse(200, _login));
      await tester.pumpAndSettle();
      expect(find.byType(ShellTodayPage), findsOneWidget);
      expect(find.byType(TodayPage), findsOneWidget);
      expect(find.byType(AppTabBar), findsOneWidget);

      await tester.tap(find.text('Try again'));
      await tester.pump();
      expect(
        find.bySemanticsLabel("Loading today's appointments"),
        findsOneWidget,
      );
      bootstrapResponse.complete(jsonResponse(200, _workspace));
      await tester.pumpAndSettle();
      expect(find.text('Example Clinic – First branch'), findsOneWidget);
      expect(tester.widget<AppHeader>(find.byType(AppHeader)).unreadCount, 1);
      expect(find.text('First patient'), findsOneWidget);
      expect(find.text('Second patient'), findsNothing);
      expect(find.text('Other day'), findsNothing);
      await tester.tap(find.text('Example Clinic – First branch'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Example Clinic – Second branch'));
      await tester.pumpAndSettle();
      expect(find.text('First patient'), findsNothing);
      expect(find.text('Second patient'), findsOneWidget);
      expect(tester.widget<AppHeader>(find.byType(AppHeader)).unreadCount, 0);
      expect(bootstrapAttempts, 2);

      await tester.tap(find.text('More'));
      await tester.pumpAndSettle();
      final logout = find.text('Log out');
      await tester.ensureVisible(logout);
      await tester.pumpAndSettle();
      await tester.tap(logout);
      await tester.pumpAndSettle();
      final logoutButton = find
          .ancestor(of: logout, matching: find.byType(InkWell))
          .first;
      expect(tester.widget<InkWell>(logoutButton).onTap, isNull);
      logoutResponse.complete(emptyResponse());
      await tester.pumpAndSettle();
      expect(find.byType(EditableText), findsNWidgets(2));
      expect(adapter.paths, ['/login', '/bootstrap', '/bootstrap', '/logout']);
      expect(sl<ApiSession>().credential, isNull);
      await sl<ApiSession>().restore();
      expect(sl<ApiSession>().credential, isNull);
    },
  );

  connectedTest('registers a clinic and handles a pending login', (
    tester,
  ) async {
    final duplicateResponse = Completer<ResponseBody>();
    final adapter = FakeHttpAdapter((request) {
      expect(request.method, 'POST');
      expect(request.headers['Authorization'], isNull);
      if (request.path == '/login') {
        return jsonResponse(403, {'message': 'clinic_pending'});
      }
      expect(request.path, '/register');
      final payload = request.data as Map<String, Object?>;
      final taken = payload['email'] == 'taken@example.test';
      expect(request.data, {
        'clinicName': 'Example Clinic',
        'email': taken ? 'taken@example.test' : 'clinic@example.test',
        'password': 'test-password',
      });
      return taken
          ? duplicateResponse.future
          : jsonResponse(201, {
              'email': 'clinic@example.test',
              'status': 'pending',
              'name': {'ar': 'Example Clinic', 'en': 'Example Clinic'},
              'updatedAt': 'opaque-version',
            });
    });
    await start(tester, adapter);
    await tester.tap(find.text('Register your clinic'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(EditableText).at(0), 'Example Clinic');
    await tester.enterText(
      find.byType(EditableText).at(1),
      'taken@example.test',
    );
    await tester.enterText(find.byType(EditableText).at(2), 'test-password');
    final submit = find.widgetWithText(AppButton, 'Send registration request');
    await tester.tap(submit);
    await tester.pumpAndSettle();
    expect(tester.widget<AppButton>(submit).disabledReason, 'Loading');
    await tester.tap(submit);
    await tester.pumpAndSettle();
    expect(adapter.paths, ['/register']);
    duplicateResponse.complete(jsonResponse(422, {'message': 'email_taken'}));
    await tester.pumpAndSettle();
    expect(tester.widget<AppButton>(submit).disabledReason, isNull);
    expect(find.text('This email is already registered.'), findsOneWidget);

    await tester.enterText(
      find.byType(EditableText).at(1),
      'clinic@example.test',
    );
    await tester.tap(submit);
    await tester.pumpAndSettle();
    expect(find.text('Your request is under review'), findsOneWidget);
    expect(find.text('Example Clinic'), findsOneWidget);
    expect(sl<ApiSession>().credential, isNull);

    await tester.tap(find.text('Back to log in'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byType(EditableText).at(0),
      'clinic@example.test',
    );
    await tester.enterText(find.byType(EditableText).at(1), 'test-password');
    await tester.tap(find.widgetWithText(AppButton, 'Log in'));
    await tester.pumpAndSettle();
    expect(find.text('Your request is under review'), findsOneWidget);
    expect(sl<ApiSession>().credential, isNull);
    expect(adapter.paths, ['/register', '/register', '/login']);
  });

  connectedTest('sends and resends a password reset email', (tester) async {
    final sendResponse = Completer<ResponseBody>();
    final resendResponse = Completer<ResponseBody>();
    var requests = 0;
    final adapter = FakeHttpAdapter((request) {
      expect(request.path, '/password/forgot');
      expect(request.method, 'POST');
      expect(request.headers['Authorization'], isNull);
      expect(request.data, {'email': 'unknown@example.test'});
      return ++requests == 1 ? sendResponse.future : resendResponse.future;
    });
    await start(tester, adapter);
    await tester.enterText(
      find.byType(EditableText).at(0),
      'unknown@example.test',
    );
    await tester.tap(find.text('Forgotten your password?'));
    await tester.pumpAndSettle();
    expect(
      tester.widget<EditableText>(find.byType(EditableText)).controller.text,
      'unknown@example.test',
    );
    final send = find.widgetWithText(AppButton, 'Send link');
    await tester.tap(send);
    await tester.pumpAndSettle();
    expect(tester.widget<AppButton>(send).disabledReason, 'Loading');
    expect(
      tester.widget<EditableText>(find.byType(EditableText)).readOnly,
      isTrue,
    );
    sendResponse.complete(emptyResponse());
    await tester.pumpAndSettle();
    expect(find.text('Link sent'), findsOneWidget);

    final resend = find.widgetWithText(AuthLink, "Didn't get it? Send again");
    await tester.tap(resend);
    await tester.pumpAndSettle();
    expect(tester.widget<AuthLink>(resend).disabledReason, 'Loading');
    await tester.tap(resend);
    await tester.pumpAndSettle();
    resendResponse.complete(emptyResponse());
    await tester.pumpAndSettle();
    expect(tester.widget<AuthLink>(resend).disabledReason, isNull);
    expect(adapter.paths, ['/password/forgot', '/password/forgot']);
    expect(sl<ApiSession>().credential, isNull);
  });

  connectedTest('a restored credential rejected by bootstrap expires', (
    tester,
  ) async {
    FlutterSecureStorage.setMockInitialValues({
      'clinic_session:${AppConfig.baseUrl}': 'expired-token',
    });
    final adapter = FakeHttpAdapter((request) {
      expect(request.path, '/bootstrap');
      expect(request.headers['Authorization'], 'Bearer expired-token');
      return jsonResponse(401, {'message': 'unauthenticated'});
    });
    await start(tester, adapter);
    expect(find.byType(EditableText), findsNWidgets(2));
    expect(
      find.textContaining('Your session on this device has ended'),
      findsOneWidget,
    );
    expect(adapter.paths, ['/bootstrap']);
    expect(sl<ApiSession>().credential, isNull);
  });

  connectedTest(
    'Schedule and Today show a phone booking made outside the app after refresh',
    (tester) async {
      FlutterSecureStorage.setMockInitialValues({
        'clinic_session:${AppConfig.baseUrl}': 'test-token',
      });
      var websiteBookingAdded = false;
      final adapter = FakeHttpAdapter((request) {
        expect(request.path, '/bootstrap');
        return jsonResponse(
          200,
          _scheduleBootstrap([
            if (websiteBookingAdded)
              {
                'id': 6,
                'branchId': 1,
                'doctorId': 7,
                'day': '2027-01-15',
                'time': '14:15',
                'patient': {
                  'name': 'Web phone patient',
                  'phone': '50000001',
                  'birthDate': '1991-04-15',
                  'specialityId': 3,
                },
              },
          ], dirty: true),
        );
      });
      await start(tester, adapter);
      await tester.tap(
        find.descendant(
          of: find.byType(AppTabBar),
          matching: find.text('Schedule'),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.byType(SchedulePage), findsOneWidget);
      expect(find.textContaining('Fahad'), findsWidgets);
      expect(find.text('Booking availability is unconfirmed'), findsOneWidget);
      expect(find.text('All times are booked'), findsNothing);
      expect(find.text('Later patient'), findsOneWidget);
      expect(find.text('Web phone patient'), findsNothing);

      final unconfirmed = find.text('Unconfirmed');
      await tester.ensureVisible(unconfirmed);
      await tester.tap(unconfirmed);
      await tester.pumpAndSettle();
      expect(find.byType(PhoneBookingPage), findsOneWidget);
      expect(
        find.text(
          'The server checks whether this time is available when you book.',
        ),
        findsOneWidget,
      );
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.byType(SchedulePage), findsOneWidget);

      await tester.tap(find.text('Later patient'));
      await tester.pumpAndSettle();
      expect(find.text('Cancel appointment'), findsNothing);
      expect(find.text('Later patient'), findsWidgets);
      await tester.tap(find.bySemanticsLabel('Close'));
      await tester.pumpAndSettle();

      websiteBookingAdded = true;
      await tester.runAsync(() => sl<TodayCubit>().refresh(fromServer: true));
      await tester.pumpAndSettle();
      expect(adapter.paths, ['/bootstrap', '/bootstrap']);
      final phonePatient = find.text('Web phone patient');
      expect(phonePatient, findsOneWidget);
      await tester.ensureVisible(phonePatient);
      await tester.tap(phonePatient);
      await tester.pumpAndSettle();
      expect(find.text('Open the time'), findsOneWidget);
      await tester.tap(find.bySemanticsLabel('Close'));
      await tester.pumpAndSettle();
      await tester.tap(
        find.descendant(
          of: find.byType(AppTabBar),
          matching: find.text('Today'),
        ),
      );
      await tester.pumpAndSettle();
      expect(phonePatient, findsOneWidget);
      expect(adapter.paths, ['/bootstrap', '/bootstrap']);
    },
  );

  connectedTest(
    'submits a phone booking with a Civil ID and shows field errors',
    (tester) async {
      FlutterSecureStorage.setMockInitialValues({
        'clinic_session:${AppConfig.baseUrl}': 'test-token',
      });
      final firstResponse = Completer<ResponseBody>();
      final writes = <RequestOptions>[];
      final adapter = FakeHttpAdapter((request) {
        if (request.path == '/bootstrap') {
          return writes.isEmpty
              ? jsonResponse(200, _scheduleBootstrap(const []))
              : jsonResponse(503, {'message': 'unavailable'});
        }
        expectSync(request.path, '/phone-bookings');
        writes.add(request);
        if (writes.length == 1) return firstResponse.future;
        return jsonResponse(201, {
          'id': 18,
          'branchId': 1,
          'doctorId': 7,
          'day': '2027-01-15',
          'time': '13:00',
        });
      });
      await start(tester, adapter);

      Future<void> tap(Finder finder) async {
        await tester.ensureVisible(finder);
        await tester.tap(finder);
        await tester.pumpAndSettle();
      }

      await tap(
        find.descendant(
          of: find.byType(AppTabBar),
          matching: find.text('Schedule'),
        ),
      );
      await tap(find.text('4 open'));
      final form = find.byType(PhoneBookingPage);
      expect(
        find.text('Closing a time is currently unavailable in the app.'),
        findsOneWidget,
      );
      final fields = find.descendant(
        of: form,
        matching: find.byType(TextField),
      );

      Future<void> enter(int index, String value) async {
        final field = fields.at(index);
        await tester.ensureVisible(field);
        await tester.enterText(field, value);
        await tester.pumpAndSettle();
      }

      Future<void> pick(String label, String value) async {
        await tap(find.descendant(of: form, matching: find.text(label)));
        await tap(find.text(value).last);
      }

      await enter(0, 'Phone test patient');
      await pick('Day', '12');
      await pick('Month', 'April');
      await pick('Year', '1990');
      await enter(1, '٠١٢٣٤٥٦٧٨٩٠١');
      await enter(2, '50001234');
      final book = find.widgetWithText(AppButton, 'Book the time');
      await tap(book);
      expect(tester.widget<AppButton>(book).disabledReason, 'Loading');
      await tap(book);
      expect(writes, hasLength(1));
      expect(writes.single.data, {
        'branchId': 1,
        'doctorId': 7,
        'day': '2027-01-15',
        'time': '13:00',
        'specialityId': 3,
        'dependantId': null,
        'name': 'Phone test patient',
        'birthDate': '1990-04-12',
        'civilId': '012345678901',
        'phone': '50001234',
      });
      final key = writes.single.headers['Idempotency-Key'];
      expect(key, isA<String>());

      firstResponse.complete(
        jsonResponse(422, {
          'message': 'validation',
          'errors': {
            'civilId': ['invalid'],
          },
        }),
      );
      await tester.pumpAndSettle();
      expect(
        tester
            .widget<AppTextField>(
              find.byWidgetPredicate(
                (widget) =>
                    widget is AppTextField && widget.label == 'Civil ID',
              ),
            )
            .errorText,
        'Check this field and try again',
      );
      await enter(1, '012345678902');
      await tap(book);
      expect(writes, hasLength(2));
      expect(writes.last.headers['Idempotency-Key'], isNot(key));
      expect(find.text('Phone test patient'), findsOneWidget);
      expect(adapter.paths, [
        '/bootstrap',
        '/phone-bookings',
        '/phone-bookings',
        '/bootstrap',
      ]);
    },
  );

  connectedTest('More all appointments shows the server day and period', (
    tester,
  ) async {
    FlutterSecureStorage.setMockInitialValues({
      'clinic_session:${AppConfig.baseUrl}': 'test-token',
    });
    final release = Completer<ResponseBody>();
    final adapter = FakeHttpAdapter((request) {
      if (request.path == '/bootstrap') {
        return jsonResponse(
          200,
          _scheduleBootstrap([
            {
              'id': 5,
              'branchId': 1,
              'doctorId': 7,
              'day': '2027-01-15',
              'time': '08:30',
              'patient': {'name': 'Phone caller'},
            },
            {
              'id': 90,
              'branchId': 1,
              'doctorId': 7,
              'day': '2027-01-15',
              'time': '13:00',
            },
          ]),
        );
      }
      expectSync(request.method, 'DELETE');
      expectSync(request.path, '/phone-bookings/90');
      return release.future;
    });
    await start(tester, adapter);
    await tester.tap(
      find.descendant(of: find.byType(AppTabBar), matching: find.text('More')),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('All appointments'));
    await tester.pumpAndSettle();

    expect(find.byType(AllAppointmentsPage), findsOneWidget);
    expect(find.text('Started patient'), findsOneWidget);
    expect(find.text('Phone caller'), findsOneWidget);
    expect(find.textContaining('3 bookings'), findsOneWidget);
    await tester.tap(find.text('Closed times (1)'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Dr Fahad').last);
    await tester.pumpAndSettle();
    final open = find.widgetWithText(AppButton, 'Open the time');
    await tester.tap(open);
    await tester.pumpAndSettle();
    expect(tester.widget<AppButton>(open).disabledReason, 'Loading');
    release.complete(emptyResponse());
    await tester.pumpAndSettle();

    expect(find.text('Closed times (1)'), findsNothing);
    expect(find.text('Phone caller'), findsOneWidget);
    await tester.tap(find.text('From – to'));
    await tester.pumpAndSettle();
    expect(find.text('Started patient'), findsOneWidget);
    expect(find.text('Phone caller'), findsOneWidget);
    expect(adapter.paths, ['/bootstrap', '/bootstrap', '/phone-bookings/90']);
  });

  Future<void> openPatients(WidgetTester tester) async {
    await tester.tap(
      find.descendant(of: find.byType(AppTabBar), matching: find.text('More')),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Patients'));
    await tester.pumpAndSettle();
    expect(find.byType(PatientsPage), findsOneWidget);
  }

  connectedTest(
    'More offers refreshes the branch list and pauses a real offer',
    (tester) async {
      FlutterSecureStorage.setMockInitialValues({
        'clinic_session:${AppConfig.baseUrl}': 'test-token',
      });
      final pause = Completer<ResponseBody>();
      var reads = 0;
      final adapter = FakeHttpAdapter((request) {
        if (request.path == '/bootstrap') {
          reads++;
          return jsonResponse(200, {
            ..._workspace,
            'offers': [
              if (reads > 1)
                {
                  'id': 5,
                  'branchId': 1,
                  'discount': 15,
                  'text': 'Follow-up discount',
                  'serviceIds': <int>[],
                  'booked': 2,
                  'paused': null,
                  'from': '2027-01-15',
                  'to': '2027-02-01',
                },
            ],
          });
        }
        expectSync(request.method, 'PUT');
        expectSync(request.path, '/branches/1/offers/5');
        expectSync(request.data, {'paused': true, 'updatedAt': 'branch-v1'});
        return pause.future;
      });
      await start(tester, adapter);
      await tester.tap(find.text('More'));
      await tester.pumpAndSettle();
      final offers = find.text('Offers');
      await tester.ensureVisible(offers);
      await tester.tap(offers);
      await tester.pumpAndSettle();

      expect(find.text('Follow-up discount'), findsOneWidget);
      final button = find.widgetWithText(AppButton, 'Pause');
      await tester.ensureVisible(button);
      await tester.tap(button);
      await tester.pumpAndSettle();
      expect(tester.widget<AppButton>(button).disabledReason, 'Loading');
      pause.complete(jsonResponse(200, {'id': 5, 'updatedAt': 'branch-v2'}));
      await tester.pumpAndSettle();

      expect(find.widgetWithText(AppButton, 'Resume'), findsOneWidget);
      expect(sl<BranchCubit>().state.selected!.hasChanges, isTrue);
      expect(adapter.paths, [
        '/bootstrap',
        '/bootstrap',
        '/branches/1/offers/5',
      ]);
    },
  );

  connectedTest('More patients uses the branch bookings from bootstrap', (
    tester,
  ) async {
    FlutterSecureStorage.setMockInitialValues({
      'clinic_session:${AppConfig.baseUrl}': 'test-token',
    });
    final adapter = FakeHttpAdapter((request) {
      expectSync(request.method, 'GET');
      expectSync(request.path, '/bootstrap');
      expectSync(request.headers['Authorization'], 'Bearer test-token');
      return jsonResponse(200, _patientWorkspace);
    });
    await start(tester, adapter);
    await openPatients(tester);

    final cards = tester.widgetList<PatientCard>(find.byType(PatientCard));
    expect(cards.map((card) => card.patient.name), [
      'Aisha Test',
      'Omar Test',
      'Zain Test',
    ]);
    final aisha = cards.first.patient;
    expect(aisha.id, '101');
    expect(aisha.bookings, 2);
    expect(aisha.lastAt, DateTime(2027, 1, 21, 11));
    expect(cards.last.patient.id, '102');
    expect(cards.last.patient.phone, aisha.phone);
    expect(cards.elementAt(1).patient.phone, isEmpty);
    expect(find.text('Phone caller'), findsNothing);
    expect(find.text('Missing identity'), findsNothing);

    final field = find.byType(TextField);
    await tester.enterText(field, '٥٠٠٠١٢٣٤');
    await tester.pumpAndSettle();
    expect(find.text('Aisha Test'), findsOneWidget);
    expect(find.text('Zain Test'), findsOneWidget);
    expect(find.text('Omar Test'), findsNothing);
    await tester.enterText(field, 'no match');
    await tester.pumpAndSettle();
    expect(find.text('No patient with this name or number'), findsOneWidget);

    sl<BranchCubit>().select('2');
    await tester.pumpAndSettle();
    expect(find.text('No patients yet'), findsOneWidget);
    expect(tester.widget<TextField>(field).controller?.text, isEmpty);
    expect(adapter.paths, ['/bootstrap', '/bootstrap']);
  });

  connectedTest('More patients retries a failed bootstrap', (tester) async {
    FlutterSecureStorage.setMockInitialValues({
      'clinic_session:${AppConfig.baseUrl}': 'test-token',
    });
    final recovery = Completer<ResponseBody>();
    var attempts = 0;
    final adapter = FakeHttpAdapter((request) {
      expectSync(request.path, '/bootstrap');
      return ++attempts == 1
          ? jsonResponse(503, {'message': 'unavailable'})
          : recovery.future;
    });
    await start(tester, adapter);
    await openPatients(tester);
    final retry = find.widgetWithText(AppButton, 'Try again');
    expect(retry, findsOneWidget);
    await tester.tap(retry);
    await tester.pump();
    expect(find.byType(SkeletonList), findsOneWidget);

    recovery.complete(jsonResponse(200, _patientWorkspace));
    await tester.pumpAndSettle();
    expect(find.text('Aisha Test'), findsOneWidget);
    expect(retry, findsNothing);
    expect(adapter.paths, ['/bootstrap', '/bootstrap']);
  });

  connectedTest('More attendance updates at the booked start time', (
    tester,
  ) async {
    FlutterSecureStorage.setMockInitialValues({
      'clinic_session:${AppConfig.baseUrl}': 'test-token',
    });
    final adapter = FakeHttpAdapter((request) {
      expectSync(request.path, '/bootstrap');
      return jsonResponse(200, _today);
    });
    await start(tester, adapter);
    await tester.tap(
      find.descendant(of: find.byType(AppTabBar), matching: find.text('More')),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Attendance'));
    await tester.pumpAndSettle();

    expect(find.byType(AttendancePage), findsOneWidget);
    expect(find.text('Started patient'), findsOneWidget);
    expect(find.text('Later patient'), findsNothing);
    clock.current = DateTime(2027, 1, 15, 11);
    await tester.pump(const Duration(hours: 2));
    await tester.pumpAndSettle();

    expect(find.text('Later patient'), findsOneWidget);
    expect(find.widgetWithText(AppButton, 'Attended'), findsNWidgets(2));
    expect(adapter.paths, ['/bootstrap', '/bootstrap']);
  });

  connectedTest('attendance disables both actions while the server saves', (
    tester,
  ) async {
    FlutterSecureStorage.setMockInitialValues({
      'clinic_session:${AppConfig.baseUrl}': 'test-token',
    });
    final response = Completer<ResponseBody>();
    final adapter = FakeHttpAdapter((request) {
      if (request.path == '/bootstrap') return jsonResponse(200, _today);
      expectSync(request.path, '/appointments/5/attendance');
      expectSync(request.data, {'updatedAt': 'v1', 'status': 'not_attended'});
      return response.future;
    });
    await start(tester, adapter);
    await tester.tap(
      find.descendant(of: find.byType(AppTabBar), matching: find.text('More')),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Attendance'));
    await tester.pumpAndSettle();
    final attended = find.widgetWithText(AppButton, 'Attended');
    final notAttended = find.widgetWithText(AppButton, 'Did not attend');
    await tester.ensureVisible(notAttended);
    await tester.tap(notAttended);
    await tester.pumpAndSettle();

    expect(tester.widget<AppButton>(attended).disabledReason, 'Loading');
    expect(tester.widget<AppButton>(notAttended).disabledReason, 'Loading');
    await tester.tap(attended);
    await tester.pump();
    expect(adapter.paths, [
      '/bootstrap',
      '/bootstrap',
      '/appointments/5/attendance',
    ]);
    expect(find.text('Started patient'), findsOneWidget);
    response.complete(jsonResponse(200, {'updatedAt': 'v2'}));
    await tester.pumpAndSettle();

    expect(find.widgetWithText(AppButton, 'Undo'), findsOneWidget);
    expect(sl<TodayCubit>().state.appointments.first.version, 'v2');
  });

  connectedTest('marks attendance, undoes it and cancels on the server', (
    tester,
  ) async {
    FlutterSecureStorage.setMockInitialValues({
      'clinic_session:${AppConfig.baseUrl}': 'test-token',
    });
    final writes = <List<Object?>>[];
    final adapter = FakeHttpAdapter((request) {
      expectSync(request.headers['Authorization'], 'Bearer test-token');
      if (request.path == '/bootstrap') return jsonResponse(200, _today);
      writes.add([request.method, request.path, request.data]);
      return switch (request.path) {
        '/appointments/5/attendance' => jsonResponse(200, {
          'updatedAt': 'v${writes.length + 1}',
        }),
        '/appointments/cancel' => emptyResponse(),
        _ => throw StateError('Unexpected endpoint'),
      };
    });
    await start(tester, adapter);
    expect(find.text('Started patient'), findsOneWidget);
    // The interface language picks the doctor's and speciality's names.
    expect(find.textContaining('Fahad'), findsWidgets);
    expect(find.textContaining('Dentistry'), findsWidgets);
    expect(find.textContaining('فهد'), findsNothing);

    Future<void> tap(Finder finder) async {
      await tester.ensureVisible(finder);
      await tester.pumpAndSettle();
      await tester.tap(finder);
      await tester.pumpAndSettle();
    }

    await tap(find.widgetWithText(AppButton, 'Attended').first);
    await tap(find.text('Undo').first);
    expect(writes, [
      [
        'PUT',
        '/appointments/5/attendance',
        {'updatedAt': 'v1', 'status': 'attended'},
      ],
      [
        'PUT',
        '/appointments/5/attendance',
        {'updatedAt': 'v2', 'status': 'confirmed'},
      ],
    ]);

    await tap(find.text('Later patient'));
    await tap(find.text('Cancel appointment'));
    await tester.enterText(find.byType(EditableText), 'Doctor away');
    await tap(find.text('Cancel appointment').last);
    expect(
      find.text('Appointment cancelled and the reason sent to the patient'),
      findsOneWidget,
    );
    expect(find.text('Later patient'), findsNothing);
    expect(writes.last, [
      'POST',
      '/appointments/cancel',
      {
        'ids': [6],
        'reason': 'Doctor away',
      },
    ]);
    expect(adapter.paths.where((p) => p == '/bootstrap'), hasLength(1));
  });
}

class _Clock implements Clock {
  DateTime current = DateTime(2027, 1, 15, 9);

  @override
  DateTime now() => current;
}

const _name = {'ar': 'عيادة', 'en': 'Example Clinic'};
const _login = {
  'token': 'test-token',
  'account': {
    'email': 'clinic@example.test',
    'status': 'approved',
    'name': _name,
    'updatedAt': 'opaque-version',
  },
};

final _workspace = {
  'account': {'name': _name, 'updatedAt': 'account-v1'},
  'newBookings': [1],
  'branches': [
    for (final (id, name) in [(1, 'First branch'), (2, 'Second branch')])
      {
        'id': id,
        'state': 'active',
        'published': true,
        'hasUnpublishedChanges': false,
        'updatedAt': 'branch-v1',
        'profile': {
          'name': {'ar': name, 'en': name},
        },
      },
  ],
  'appointments': [
    for (final (id, branchId, name, day) in [
      (1, 1, 'First patient', '2027-01-15'),
      (2, 2, 'Second patient', '2027-01-15'),
      (3, 1, 'Other day', '2027-01-16'),
    ])
      {
        'id': id,
        'branchId': branchId,
        'day': day,
        'time': '10:00',
        'status': 'confirmed',
        'patient': {
          'name': {'ar': name, 'en': name},
        },
      },
  ],
};

final _patientWorkspace = <String, Object?>{
  ..._workspace,
  'appointments': [
    _patientVisit(11, patientId: 101, name: 'Aisha Test', phone: '5000-1234'),
    // The later cancellation still counts. Its incomplete name does not
    // replace the named visit's patient details.
    _patientVisit(12, patientId: 101, day: '2027-01-21', status: 'cancelled'),
    _patientVisit(13, patientId: 102, name: 'Zain Test', phone: '5000-1234'),
    _patientVisit(14, patientId: 103, name: 'Omar Test'),
    _patientVisit(15, name: 'Missing identity'),
  ],
  'blocked': [
    {
      'id': 11,
      'branchId': 1,
      'doctorId': 7,
      'day': '2027-01-15',
      'time': '10:00',
      'patient': {'name': 'Phone caller', 'phone': '50009999'},
    },
  ],
};

Map<String, Object?> _patientVisit(
  int id, {
  int? patientId,
  String? name,
  String? phone,
  String day = '2027-01-15',
  String status = 'confirmed',
}) => {
  'id': id,
  'branchId': 1,
  'doctorId': 7,
  'day': day,
  'time': '11:00',
  'status': status,
  'updatedAt': 'appointment-v1',
  'patient': {
    'id': ?patientId,
    'name': name == null ? null : {'ar': '', 'en': name},
    'phone': phone,
  },
};

final _today = {
  ..._workspace,
  'newBookings': <Object?>[],
  'doctors': [
    {
      'id': 7,
      'name': {'ar': 'فهد', 'en': 'Fahad'},
    },
  ],
  'branches': [
    {
      'id': 1,
      'state': 'active',
      'published': true,
      'hasUnpublishedChanges': false,
      'updatedAt': 'branch-v1',
      'profile': {
        'name': {'ar': 'الفرع', 'en': 'First branch'},
        'departments': [
          {
            'id': 3,
            'name': {'ar': 'الأسنان', 'en': 'Dentistry'},
            'services': <Object?>[],
          },
        ],
      },
    },
  ],
  'appointments': [
    for (final (id, name, time) in [
      (5, 'Started patient', '08:30'),
      (6, 'Later patient', '11:00'),
    ])
      {
        'id': id,
        'branchId': 1,
        'doctorId': 7,
        'specialityId': 3,
        'day': '2027-01-15',
        'time': time,
        'status': 'confirmed',
        'updatedAt': 'v1',
        'patient': {
          'name': {'ar': name, 'en': name},
        },
      },
  ],
};

Map<String, Object?> _scheduleBootstrap(
  List<Object?> blocked, {
  bool dirty = false,
}) => {
  ..._today,
  if (dirty)
    'branches': [
      for (final branch in _today['branches']! as List<Map<String, Object?>>)
        {...branch, 'hasUnpublishedChanges': true},
    ],
  'blocked': blocked,
  'doctors': [
    {
      'id': 7,
      'branchId': 1,
      'name': {'ar': 'فهد', 'en': 'Fahad'},
      'specialities': [3],
      'weekly': [
        for (var index = 0; index < 7; index++)
          {
            'enabled': index == 5,
            'times': ['08:00', '13:00'],
            if (index == 5) 'capacity': {'13:00': 4},
          },
      ],
    },
  ],
};
